/**
 * Handle POST requests
 * Expects JSON: { "students": [ { ...student1 }, { ...student2 } ] }
 */
function doPost(e) {
  var lock = LockService.getScriptLock();
  lock.tryLock(30000); // Wait up to 30s for other processes to finish

  try {
    var doc = SpreadsheetApp.getActiveSpreadsheet();
    var sheet = doc.getActiveSheet();
    
    // Parse the JSON body
    var rawData = e.postData.contents;
    var jsonPayload = JSON.parse(rawData);
    var studentsList = jsonPayload.students;

    if (!studentsList || !Array.isArray(studentsList)) {
      throw new Error("Invalid format: 'students' array missing.");
    }

    var results = [];

    // Process each student
    studentsList.forEach(function(data) {
      var studentId = data.no_etudiant;
      var leoId = data.no_leo;
      var prenom = data.prenom;
      var nom = data.nom;
      
      // Timestamp from the scanner app
      var scanTime = new Date(data.timestamp); 
      
      // --- NEW LOGIC: DETECT PASSAGE TYPE ---
      // If leoId contains "MANUEL", it means manual entry (card forgotten)
      var passageType = "Carte (NFC)";
      if (String(leoId).toUpperCase().indexOf("MANUEL") !== -1) {
        passageType = "Oubli (Saisie Manuelle)";
      }

      // 1. ROBUST SEARCH: Find if student exists
      var rowIndex = findRowIndex(sheet, studentId);
      var status = "";
      
      if (rowIndex == -1) {
        // --- SCENARIO A: STUDENT NOT FOUND -> NEW ROW (ENTRY) ---
        // This handles the "first one will be when the student enters" requirement
        var newRow = [
          formatDate(scanTime),  // A: Timestamp (Date Only)
          studentId,             // B: ID
          leoId,                 // C: Leo
          prenom,                // D: First Name
          nom,                   // E: Last Name
          formatTime(scanTime),  // F: Entry Time (Fixed Column 6)
          "",                    // G: Exit Time (Empty initially)
          passageType            // H: Type (New Column 8)
        ];
        sheet.appendRow(newRow);
        status = "Entrée (Start)";
      } else {
        // --- SCENARIO B: STUDENT FOUND -> UPDATE EXIT COLUMN --- 
        
        // We explicitly target Column 7 (G) for the Exit time.
        // This fulfills the requirement: "override whatever was in the second column cell"
        var exitColumnIndex = 7; 

        // Write/Overwrite the timestamp in Column G
        sheet.getRange(rowIndex, exitColumnIndex).setValue(formatTime(scanTime));
        status = "Sortie (Updated)";
      }
      
      results.push({
        "id": studentId,
        "name": prenom + " " + nom,
        "status": status,
        "type": passageType
      });
    });

    // --- VISUAL IMPROVEMENT ---
    // Auto-resize columns A to H (1 to 8) to fit content perfectly
    sheet.autoResizeColumns(1, 8);

    return ContentService.createTextOutput(JSON.stringify({
      "status": "success",
      "processed": results
    })).setMimeType(ContentService.MimeType.JSON);

  } catch (error) {
    return ContentService.createTextOutput(JSON.stringify({
      "status": "error",
      "message": error.toString()
    })).setMimeType(ContentService.MimeType.JSON);
  } finally {
    lock.releaseLock();
  }
}

// --- HELPER FUNCTIONS ---

// Improved Finder: Converts both to String, trims spaces, and standardizes case
function findRowIndex(sheet, idToFind) {
  var data = sheet.getDataRange().getValues();
  // Clean the ID we are looking for: String -> Trim -> UpperCase
  var searchId = String(idToFind).trim().toUpperCase();
  // Loop through rows (skip header row 0)
  for (var i = 1; i < data.length; i++) {
    // Clean the ID in the sheet (Column B is index 1)
    var sheetId = String(data[i][1]).trim().toUpperCase();
    if (sheetId === searchId) { 
      return i + 1; // Return the actual row number (1-based)
    }
  }
  return -1;
}

function formatTime(date) {
  return Utilities.formatDate(date, Session.getScriptTimeZone(), "HH:mm:ss");
}

function formatDate(date) {
  return Utilities.formatDate(date, Session.getScriptTimeZone(), "dd/MM/yyyy");
}