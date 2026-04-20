@AccessControl.authorizationCheck: #NOT_REQUIRED 
@EndUserText.label: 'Sales Order Item Consumption View' 
@Search.searchable: true 
@Metadata.ignorePropagatedAnnotations: true 
@Metadata.allowExtensions: true 
define view entity ZRMD_SALES_OC 
 as projection on ZRMD_SALES_O 
{ 
 key SalesDocument, 
 key SalesItemnumber, 
     @Search.defaultSearchElement: true 
     Material, 
     Plant, 
     @Semantics.quantity.unitOfMeasure: 'Quantityunits' 
     Quantity, 
     Quantityunits, 
     LocalCreatedBy, 
     LocalCreatedAt, 
     LocalLastChangedBy, 
     LocalLastChangedAt, 
     
     /* Associations */ 
     // This links back to the Header Consumption View 

 
     _salesHeader : redirected to parent ZRMD_SALES_C 
} 
