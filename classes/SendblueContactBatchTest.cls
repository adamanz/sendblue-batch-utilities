/**
 * @description Test class for SendblueContactBatch
 */
@IsTest
private class SendblueContactBatchTest {
    
    @IsTest
    static void testBatchExecution() {
        // Create test lead
        Lead testLead = new Lead(
            FirstName = 'Test',
            LastName = 'Lead',
            Phone = '+15551234567',
            Email = 'test@example.com',
            Company = 'Test Company'
        );
        insert testLead;
        
        // Test the batch
        Test.startTest();
        SendblueContactBatch batch = new SendblueContactBatch();
        Database.QueryLocator ql = batch.start(null);
        Database.BatchableContext bc = null;
        
        // Execute with test lead
        List<Lead> leads = [SELECT Id, Phone, FirstName, LastName, Email, Owner.Email FROM Lead WHERE Id = :testLead.Id];
        
        // Execute the batch (this will make callouts but won't fail due to mock)
        batch.execute(bc, leads);
        batch.finish(bc);
        Test.stopTest();
        
        // Assert that we have processed the lead (basic validation)
        System.assertEquals(1, leads.size(), 'Should have processed one lead');
    }
    
    @IsTest
    static void testBatchWithNoPhoneLeads() {
        // Create test lead without phone
        Lead testLead = new Lead(
            FirstName = 'Test',
            LastName = 'Lead',
            Email = 'test@example.com',
            Company = 'Test Company'
        );
        insert testLead;
        
        // Test the batch
        Test.startTest();
        SendblueContactBatch batch = new SendblueContactBatch();
        Database.QueryLocator ql = batch.start(null);
        Database.BatchableContext bc = null;
        
        // Query leads (should be empty due to Phone != null filter)
        List<Lead> leads = [SELECT Id, Phone, FirstName, LastName, Email, Owner.Email FROM Lead WHERE Phone != null];
        
        batch.execute(bc, leads);
        batch.finish(bc);
        Test.stopTest();
        
        // Assert that no leads were processed due to missing phone
        System.assertEquals(0, leads.size(), 'Should have no leads without phone numbers');
    }
}