/**
 * @description Batch class to process leads and create Sendblue contacts
 */
public class SendblueContactBatch implements Database.Batchable<sObject> {
    
    public Database.QueryLocator start(Database.BatchableContext bc) {
        // Query for the last 1000 leads including converted ones
        // Order by CreatedDate DESC to get the most recent ones
        return Database.getQueryLocator([
            SELECT Id, Phone, FirstName, LastName, Email, Owner.Email
            FROM Lead 
            WHERE Phone != null
            ORDER BY CreatedDate DESC 
            LIMIT 1000
        ]);
    }
    
    public void execute(Database.BatchableContext bc, List<Lead> leads) {
        List<SendblueContactManager.ContactRequest> contactRequests = new List<SendblueContactManager.ContactRequest>();
        
        // Convert leads to contact requests
        for (Lead lead : leads) {
            SendblueContactManager.ContactRequest request = new SendblueContactManager.ContactRequest();
            request.phoneNumber = lead.Phone;
            request.firstName = lead.FirstName;
            request.lastName = lead.LastName;
            request.email = lead.Email;
            request.assignedToEmail = lead.Owner.Email;
            
            contactRequests.add(request);
        }
        
        // Process in smaller batches to avoid callout limits
        Integer batchSize = 10; // Process 10 at a time to stay within limits
        for (Integer i = 0; i < contactRequests.size(); i += batchSize) {
            Integer endIndex = Math.min(i + batchSize, contactRequests.size());
            List<SendblueContactManager.ContactRequest> batch = new List<SendblueContactManager.ContactRequest>();
            
            for (Integer j = i; j < endIndex; j++) {
                batch.add(contactRequests[j]);
            }
            
            try {
                List<SendblueContactManager.ContactResult> results = SendblueContactManager.createOrUpdateContacts(batch);
                
                // Log results for monitoring
                for (Integer k = 0; k < results.size(); k++) {
                    SendblueContactManager.ContactResult result = results[k];
                    if (result.success) {
                        System.debug(LoggingLevel.INFO, 'Successfully created contact for phone: ' + batch[k].phoneNumber);
                    } else {
                        System.debug(LoggingLevel.ERROR, 'Failed to create contact for phone: ' + batch[k].phoneNumber + 
                                   ', Error: ' + result.errorMessage);
                    }
                }
            } catch (Exception e) {
                System.debug(LoggingLevel.ERROR, 'Error processing contact batch: ' + e.getMessage());
            }
        }
    }
    
    public void finish(Database.BatchableContext bc) {
        System.debug(LoggingLevel.INFO, 'SendblueContactBatch completed');
    }
}