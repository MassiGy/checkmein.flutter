/**
 * Handle POST requests from Flutter
 * Expects a JSON payload: { "students": [ { ...student1 }, { ...student2 } ] }
 */
function doPost(e) {
  var lock = LockService.getScriptLock();
  // Wait up to 30 seconds to avoid collisions during batch writes
  lock.tryLock(30000); 

  try {
    var doc = SpreadsheetApp.getActiveSpreadsheet();
    var sheet = doc.getActiveSheet();
    
    // Parse the JSON body
    var rawData = e.postData.contents;
    var jsonPayload = JSON.parse(rawData);
    
    // Check if we received a list of students
    var studentsList = jsonPayload.students;
    
    if (!studentsList || !Array.isArray(studentsList)) {
      throw new Error("Invalid format: 'students' array missing.");
    }

    var results = [];

    // Process each student in the batch
    studentsList.forEach(function(data) {
      var studentId = data.no_etudiant;
      var leoId = data.no_leo;
      var prenom = data.prenom;
      var nom = data.nom;
      
      // CRITICAL: Use the timestamp sent from the App (scan time), not Server time
      var scanTime = new Date(data.timestamp); 
      
      // Find if student exists
      var rowIndex = findRowIndex(sheet, studentId);
      var status = "";
      
      if (rowIndex == -1) {
        // --- ENTRY (New Row) ---
        var newRow = [
          scanTime,            // A: Timestamp (Scan time)
          studentId,           // B: ID
          leoId,               // C: Leo
          prenom,              // D: First Name
          nom,                 // E: Last Name
          formatTime(scanTime),// F: Entry Time
          ""                   // G: Exit Time (Empty)
        ];
        sheet.appendRow(newRow);
        status = "Entrée";
      } else {
        // --- EXIT (Update Row) ---
        var exitCell = sheet.getRange(rowIndex, 7); // Column G
        if (exitCell.getValue() === "") {
          exitCell.setValue(formatTime(scanTime));
          status = "Sortie";
        } else {
          status = "Déjà sorti";
        }
      }
      
      results.push({
        "id": studentId,
        "name": prenom + " " + nom,
        "status": status
      });
    });

    var responseOutput = {
      "status": "success",
      "processed_count": results.length,
      "details": results
    };

    return ContentService.createTextOutput(JSON.stringify(responseOutput))
      .setMimeType(ContentService.MimeType.JSON);

  } catch (error) {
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

// Helper: Find row by Student ID (Column B/Index 1)
function findRowIndex(sheet, idToFind) {
  var data = sheet.getDataRange().getValues();
  for (var i = 1; i < data.length; i++) {
    if (data[i][1] == idToFind) { // strict equality might need type check
      return i + 1;
    }
  }
  return -1;
}

// Helper: Format time HH:mm:ss
function formatTime(date) {
  return Utilities.formatDate(date, Session.getScriptTimeZone(), "HH:mm:ss");
}