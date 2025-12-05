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
      
      // 1. ROBUST SEARCH: Find if student exists
      var rowIndex = findRowIndex(sheet, studentId);
      var status = "";
      
      if (rowIndex == -1) {
        // --- SCENARIO A: STUDENT NOT FOUND -> NEW ROW (ENTRY) ---
        var newRow = [
          formatDate(scanTime), // A: Timestamp (Date Only)
          studentId,           // B: ID
          leoId,               // C: Leo
          prenom,              // D: First Name
          nom,                 // E: Last Name
          formatTime(scanTime),// F: Entry Time
          ""                   // G: Exit Time (Empty)
        ];
        sheet.appendRow(newRow);
        status = "Entrée (Nouveau)";
      } else {
        // --- SCENARIO B: STUDENT FOUND -> ADD TIME TO EXISTING ROW --- 
        
        // Get the entire row data to find the next empty column
        var lastCol = Math.max(sheet.getLastColumn(), 10); // Check at least 10 cols
        var rowValues = sheet.getRange(rowIndex, 1, 1, lastCol).getValues()[0];
        
        var targetCol = -1;
        
        // Start checking from Index 6 (Column G) for the first empty cell
        for (var i = 6; i < rowValues.length; i++) {
          if (rowValues[i] === "") {
            targetCol = i + 1; // Found empty spot
            break;
          }
        }
        
        // If row is full, append to the very end
        if (targetCol === -1) {
          targetCol = sheet.getLastColumn() + 1;
        }

        // Write the timestamp in the found column
        sheet.getRange(rowIndex, targetCol).setValue(formatTime(scanTime));
        status = "Sortie/Update (Col " + targetCol + ")";
      }
      
      results.push({
        "id": studentId,
        "name": prenom + " " + nom,
        "status": status
      });
    });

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