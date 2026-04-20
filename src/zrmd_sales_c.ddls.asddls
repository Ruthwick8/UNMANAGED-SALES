@AccessControl.authorizationCheck: #NOT_REQUIRED 
@EndUserText.label: 'Sales Order Header Consumption View' 
@Search.searchable: true 
@Metadata.ignorePropagatedAnnotations: true 
@Metadata.allowExtensions: true 
define root view entity ZRMD_SALES_C 
 provider contract transactional_query 
 as projection on ZRMD_SALES_I 
{ 
 key SalesDocument, 
     SalesDocumentType, 
     OrderReason, 
     SalesOrganization, 
     DistributionChannel, 
     Division, 
     @Search.defaultSearchElement: true 
     SalesOffice, 
     SalesGroup, 
     @Semantics.amount.currencyCode: 'Currency' 
     NetPrice, 
     Currency, 
     LocalCreatedBy, 
     LocalCreatedAt, 
     LocalLastChangedBy, 
     LocalLastChangedAt, 
     
     /* Associations */ 

 
     // This links to the Item Consumption View (which you will create in the next 

     _salesitem : redirected to composition child ZRMD_SALES_OC 
} 
