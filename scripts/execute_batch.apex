// Anonymous Apex script to execute SendblueContactBatch
// This will process the last 1000 leads (including converted ones) and create Sendblue contacts

SendblueContactBatch batch = new SendblueContactBatch();
Id batchId = Database.executeBatch(batch, 200); // Process 200 leads per batch

System.debug('SendblueContactBatch started with ID: ' + batchId);
System.debug('Monitor the batch job in Setup > Apex Jobs or using: SELECT Id, Status, JobItemsProcessed, TotalJobItems, CreatedDate FROM AsyncApexJob WHERE Id = \'' + batchId + '\'');