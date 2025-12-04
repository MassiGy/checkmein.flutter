// This is our small web app script that we will have to add for our spread sheet
// instance on google, then we will deploy it as a web app that is usable by everyone
// and then we will get the generated that will be the bases of our Qr Code.

// TODO: maybe we need to add the student modal here to be able to correclty
//  deconstruct the data

function doPost(e) {
  var sheet = SpreadsheetApp.getActiveSpreadsheet().getSheets()[0]; // Auto-select first sheet

  try {
    var data = JSON.parse(e.postData.contents);


    var message = data.message;
    sheet.appendRow(message);

    return ContentService
      .createTextOutput(JSON.stringify({ result: 'Success' }))
      .setMimeType(ContentService.MimeType.JSON);
  } catch (error) {
    return ContentService
      .createTextOutput(JSON.stringify({ result: 'Error', error: error.message }))
      .setMimeType(ContentService.MimeType.JSON);
  }
}



// more advanced script
function doPost(e) {
  const sheet = SpreadsheetApp.getActiveSpreadsheet().getSheets()[0];

  try {
    const data = JSON.parse(e.postData.contents);
    const student = data.message;

    if (!Array.isArray(student) || student.length < 4) {
      throw new Error("Invalid student data format. Expected an array of at least 4 values.");
    }

    const [firstName, lastName, studentId, studentCardNumber] = student.map(item => String(item).trim());
    const timestamp = new Date();

    const lastRow = sheet.getLastRow();
    const idColumn = 3; // Column C: studentId
    let foundRow = -1;

    // Search for existing studentId (column 3)
    for (let row = 2; row <= lastRow; row++) {
      const cellValue = sheet.getRange(row, idColumn).getValue();
      if (String(cellValue).trim() === studentId) {
        foundRow = row;
        break;
      }
    }

    if (foundRow === -1) {
      // Student not found: add a new row with their info + arrival time
      lastRow.setValues([
        firstName,
        lastName,
        studentId,
        studentCardNumber,
        timestamp, // Column E: Arrival Time
      ]);
    } else {
      // Student found: write departure time in next empty cell on their row
      const rowValues = sheet.getRange(foundRow, 1, 1, sheet.getLastColumn()).getValues()[0];

      // Find next empty column in the row
      let nextEmptyCol = rowValues.findIndex(cell => cell === "");
      if (nextEmptyCol === -1) {
        nextEmptyCol = rowValues.length;
      }

      // Add timestamp to next empty cell (remember 1-indexed column numbers)
      sheet.getRange(foundRow, nextEmptyCol + 1).setValue(timestamp);
    }

    return ContentService
      .createTextOutput(JSON.stringify({ result: "Success" }))
      .setMimeType(ContentService.MimeType.JSON);

  } catch (error) {
    return ContentService
      .createTextOutput(JSON.stringify({ result: "Error", error: error.message }))
      .setMimeType(ContentService.MimeType.JSON);
  }
}
