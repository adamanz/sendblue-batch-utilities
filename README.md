# Sendblue Batch Utilities

This repository contains utility batch classes for Sendblue Salesforce integrations.

## SendblueContactBatch

A batch class designed to process leads and create corresponding contacts in Sendblue via API.

### Purpose

This batch job processes the last 1000 leads (including converted ones) from your Salesforce org and creates contacts in Sendblue using the existing `SendblueContactManager` functionality.

### Features

- **Safe Processing**: Processes contacts in small batches to respect API limits (10 at a time)
- **Includes Converted Leads**: No filter on Lead status - processes all leads with phone numbers
- **Phone Number Required**: Only processes leads that have phone numbers
- **Uses Existing Logic**: Leverages your existing `SendblueContactManager` class
- **Error Handling**: Comprehensive logging of success/failure for each contact creation
- **Monitoring Support**: Provides batch job ID for progress tracking

### Files

- `classes/SendblueContactBatch.cls` - Main batch class
- `classes/SendblueContactBatch.cls-meta.xml` - Metadata for batch class  
- `classes/SendblueContactBatchTest.cls` - Test class for code coverage
- `classes/SendblueContactBatchTest.cls-meta.xml` - Metadata for test class
- `scripts/execute_batch.apex` - Anonymous Apex script to run the batch

### Prerequisites

1. **SendblueContactManager**: Your org must have the `SendblueContactManager` class deployed
2. **Named Credentials**: SendblueAPI Named Credential must be configured
3. **Permissions**: User executing the batch must have appropriate permissions

### Deployment

Deploy the batch classes to your Salesforce org:

```bash
sf project deploy start --source-dir classes --target-org YourOrgAlias
```

### Execution

Run the batch job using the Salesforce CLI:

```bash
sf apex run --file scripts/execute_batch.apex --target-org YourOrgAlias
```

Or execute this Anonymous Apex code:

```apex
SendblueContactBatch batch = new SendblueContactBatch();
Id batchId = Database.executeBatch(batch, 200);
System.debug('Batch started with ID: ' + batchId);
```

### Monitoring

Monitor the batch job progress:

1. **Salesforce Setup**: Navigate to Setup > Apex Jobs
2. **SOQL Query**: 
   ```sql
   SELECT Id, Status, JobItemsProcessed, TotalJobItems, CreatedDate 
   FROM AsyncApexJob 
   WHERE Id = 'YOUR_BATCH_ID'
   ```

### Technical Details

- **Batch Size**: Processes 200 leads per batch execution
- **API Limits**: Groups API calls in batches of 10 to stay within callout limits
- **Query**: `SELECT Id, Phone, FirstName, LastName, Email, Owner.Email FROM Lead WHERE Phone != null ORDER BY CreatedDate DESC LIMIT 1000`
- **Error Handling**: Failed contacts are logged with detailed error messages

### Customization

To modify the batch for different requirements:

- **Change lead count**: Update the `LIMIT` in the SOQL query
- **Modify batch size**: Change the second parameter in `Database.executeBatch(batch, 200)`
- **Add fields**: Update the query and contact request mapping
- **Filter criteria**: Modify the WHERE clause in the query

### Support

This utility is designed for one-time batch processing of leads. For ongoing synchronization, consider implementing trigger-based or scheduled solutions.