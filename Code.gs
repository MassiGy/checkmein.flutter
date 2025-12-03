// C'est la fonction qui gère les requêtes HTTP POST venant de l'appli Flutter
function doPost(e) {
  // On utilise un verrou pour éviter que deux scans simultanés ne corrompent le fichier
  var lock = LockService.getScriptLock();
  lock.tryLock(10000); // On attend jusqu'à 10 sec si le script est occupé

  try {
    var doc = SpreadsheetApp.getActiveSpreadsheet();
    var sheet = doc.getActiveSheet();
    
    // 1. Parsing des données envoyées par Flutter
    // Les clés doivent correspondre exactement au .toJson() du modèle Flutter
    var rawData = e.postData.contents;
    var data = JSON.parse(rawData);
    
    var studentId = data.no_etudiant;
    var leoId = data.no_leo;
    var prenom = data.prenom;
    var nom = data.nom;
    var timeScanned = new Date(); // On utilise l'heure de réception du serveur pour être sûr
    
    // 2. Vérification : Est-ce une Entrée ou une Sortie ? 
    // On cherche si l'étudiant est déjà dans la liste
    var rowIndex = findRowIndex(sheet, studentId);
    
    var status = "";
    
    if (rowIndex == -1) {
      // CAS 1 : L'étudiant n'est pas trouvé -> C'est une ENTREE (Création) [cite: 8]
      var newRow = [
        timeScanned, // Timestamp global
        studentId,
        leoId,
        prenom,
        nom,
        formatTime(timeScanned), // Heure d'arrivée
        ""                       // Heure de sortie (vide pour l'instant)
      ];
      sheet.appendRow(newRow);
      status = "Entrée enregistrée";
      
    } else {
      // CAS 2 : L'étudiant existe déjà -> C'est une SORTIE (Mise à jour) 
      // On met à jour la colonne G (index 7) pour l'heure de sortie
      // Note: On assume que la structure des colonnes est fixe (A=Timestamp, F=Entrée, G=Sortie)
      var exitCell = sheet.getRange(rowIndex, 7);
      
      // On vérifie qu'il n'est pas déjà sorti pour éviter d'écraser
      if (exitCell.getValue() === "") {
        exitCell.setValue(formatTime(timeScanned));
        status = "Sortie enregistrée";
      } else {
        status = "Déjà sorti (Ignoré)";
      }
    }

    // 3. Retourner une réponse succès (JSON) au service Flutter [cite: 13]
    var result = {
      "status": "success",
      "message": status,
      "student": prenom + " " + nom
    };
    
    return ContentService.createTextOutput(JSON.stringify(result))
      .setMimeType(ContentService.MimeType.JSON);

  } catch (error) {
    // Gestion d'erreur retournée à l'appli
    var errorResult = {
      "status": "error",
      "message": error.toString()
    };
    return ContentService.createTextOutput(JSON.stringify(errorResult))
      .setMimeType(ContentService.MimeType.JSON);
      
  } finally {
    lock.releaseLock();
  }
}

// Fonction utilitaire pour trouver la ligne d'un étudiant via son ID
function findRowIndex(sheet, idToFind) {
  var data = sheet.getDataRange().getValues();
  // On commence à la ligne 1 (index 1) pour sauter les en-têtes
  for (var i = 1; i < data.length; i++) {
    // On suppose que l'ID étudiant est dans la colonne B (index 1 du tableau)
    if (data[i][1] == idToFind) {
      return i + 1; // +1 car les rangées Sheet commencent à 1
    }
  }
  return -1;
}

// Formatage simple de l'heure HH:mm:ss
function formatTime(date) {
  return Utilities.formatDate(date, Session.getScriptTimeZone(), "HH:mm:ss");
}

// Fonction utilitaire pour initialiser les en-têtes (à lancer une fois manuellement)
function setupSheet() {
  var sheet = SpreadsheetApp.getActiveSpreadsheet().getActiveSheet();
  sheet.clear();
  sheet.appendRow(["Timestamp", "No Etudiant", "No Leo", "Prénom", "Nom", "Heure Arrivée", "Heure Sortie"]);
}