CLASS lhc_SalesOrderHdr DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

     METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
     IMPORTING REQUEST requested_authorizations FOR SalesOrderHdr RESULT result.
   METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
     IMPORTING keys REQUEST requested_authorizations FOR SalesOrderHdr RESULT result.
   METHODS create FOR MODIFY
     IMPORTING entities FOR CREATE SalesOrderHdr.
   METHODS update FOR MODIFY
     IMPORTING entities FOR UPDATE SalesOrderHdr.
   METHODS delete FOR MODIFY
     IMPORTING keys FOR DELETE SalesOrderHdr.
   METHODS read FOR READ
     IMPORTING keys FOR READ SalesOrderHdr RESULT result.
   METHODS lock FOR LOCK
     IMPORTING keys FOR LOCK SalesOrderHdr.
   METHODS rba_Salesitem FOR READ
     IMPORTING keys_rba FOR READ SalesOrderHdr\_salesitem FULL result_requested RESULT result LINK
association_links.
   METHODS cba_Salesitem FOR MODIFY
     IMPORTING entities_cba FOR CREATE SalesOrderHdr\_salesitem.
ENDCLASS.
CLASS lhc_salesorderhdr IMPLEMENTATION.
 METHOD get_global_authorizations.
   " FIXED: Only check %create because only CREATE is defined as global in BDEF
   IF requested_authorizations-%create EQ if_abap_behv=>auth-allowed.
     result-%create = if_abap_behv=>auth-allowed.
   ENDIF.
 ENDMETHOD.
 METHOD get_instance_authorizations.
   " Standard instance authorization
 ENDMETHOD.
 METHOD create.
   DATA: ls_sales_hdr TYPE zrmd_header.
   " Safety Check: Ensure Utility is bound
   DATA(lo_util) = zcl_rmd_util_146=>get_instance( ).
   IF lo_util IS NOT BOUND.
     RETURN.
   ENDIF.
   LOOP AT entities INTO DATA(ls_entities).
     ls_sales_hdr = CORRESPONDING #( ls_entities MAPPING FROM ENTITY ).
     IF ls_sales_hdr-salesdocument IS NOT INITIAL.
       " Check if already exists in DB
       SELECT SINGLE FROM zrmd_header FIELDS *
         WHERE salesdocument = @ls_sales_hdr-salesdocument


         INTO @DATA(ls_db_data).
       IF sy-subrc NE 0.
         " Save Data to Buffer
         lo_util->set_hdr_value(
           EXPORTING im_sales_hdr = ls_sales_hdr
           IMPORTING ex_created   = DATA(lv_created) ).
         IF lv_created EQ abap_true.
           APPEND VALUE #( %cid = ls_entities-%cid
                           salesdocument = ls_sales_hdr-salesdocument ) TO mapped-salesorderhdr.
           " Ensure ZCIT_MSG exists in SE91
           APPEND VALUE #( %cid = ls_entities-%cid
                           salesdocument = ls_sales_hdr-salesdocument
                           %msg = new_message( id       = 'ZRMD_MSG'
                                               number   = 001
                                               v1       = 'Sales Order Created'
                                               severity = if_abap_behv_message=>severity-success )
                          ) TO reported-salesorderhdr.
         ENDIF.
       ELSE.
         " Record already exists
         APPEND VALUE #( %cid = ls_entities-%cid
                         salesdocument = ls_sales_hdr-salesdocument ) TO failed-salesorderhdr.
         APPEND VALUE #( %cid = ls_entities-%cid
                         salesdocument = ls_sales_hdr-salesdocument
                         %msg = new_message( id       = 'ZRMD_MSG'
                                             number   = 002
                                             v1       = 'Duplicate Sales Order'
                                             severity = if_abap_behv_message=>severity-error )
                        ) TO reported-salesorderhdr.
       ENDIF.
     ENDIF.
   ENDLOOP.
 ENDMETHOD.
 METHOD update.
   DATA: ls_sales_hdr TYPE zRMD_header.
   DATA(lo_util) = zcl_rmd_util_146=>get_instance( ).
   LOOP AT entities INTO DATA(ls_entities).
     ls_sales_hdr = CORRESPONDING #( ls_entities MAPPING FROM ENTITY ).
     IF ls_sales_hdr-salesdocument IS NOT INITIAL.
       lo_util->set_hdr_value(
           EXPORTING im_sales_hdr = ls_sales_hdr
           IMPORTING ex_created   = DATA(lv_created) ).
       IF lv_created EQ abap_true.
          APPEND VALUE #( salesdocument = ls_sales_hdr-salesdocument ) TO mapped-salesorderhdr.
       ENDIF.
     ENDIF.
   ENDLOOP.
 ENDMETHOD.
 METHOD delete.
   DATA: ls_sales_hdr_key TYPE zcl_rmd_util_146=>ty_sales_hdr.
   DATA(lo_util) = zcl_rmd_util_146=>get_instance( ).
   LOOP AT keys INTO DATA(ls_key).


     CLEAR ls_sales_hdr_key.
     ls_sales_hdr_key-salesdocument = ls_key-salesdocument.
     " Mark for deletion in buffer
     lo_util->set_hdr_deletion_flag( im_so_delete = abap_true ).
     lo_util->set_hdr_t_deletion( im_sales_doc = ls_sales_hdr_key ).
     APPEND VALUE #(
                     salesdocument = ls_key-salesdocument
                     %msg = new_message( id       = 'ZRMD_MSG'
                                         number   = 001
                                         v1       = 'Order Deleted'
                                         severity = if_abap_behv_message=>severity-success )
                   ) TO reported-salesorderhdr.
   ENDLOOP.
 ENDMETHOD.
 METHOD read.
   LOOP AT keys INTO DATA(ls_key).
     SELECT SINGLE FROM zrmd_header FIELDS *
       WHERE salesdocument = @ls_key-SalesDocument
       INTO @DATA(ls_hdr).
     IF sy-subrc = 0.
       APPEND CORRESPONDING #( ls_hdr ) TO result.
     ENDIF.
   ENDLOOP.
 ENDMETHOD.
 METHOD lock.
 ENDMETHOD.
 METHOD rba_Salesitem.
 ENDMETHOD.
 METHOD cba_Salesitem.
   DATA: ls_sales_itm TYPE zrmd_itm.
   DATA(lo_util) = zcl_rmd_util_146=>get_instance( ).
   LOOP AT entities_cba INTO DATA(ls_entities_cba).
     LOOP AT ls_entities_cba-%target INTO DATA(ls_item_create).
       ls_sales_itm = CORRESPONDING #( ls_item_create MAPPING FROM ENTITY ).
       ls_sales_itm-salesdocument = ls_entities_cba-SalesDocument.
       IF ls_sales_itm-salesdocument IS NOT INITIAL AND ls_sales_itm-salesitemnumber IS NOT INITIAL.
            lo_util->set_itm_value( EXPORTING im_sales_itm = ls_sales_itm
                                    IMPORTING ex_created   = DATA(lv_created) ).
            IF lv_created = abap_true.
              APPEND VALUE #( %cid = ls_item_create-%cid
                              salesdocument = ls_sales_itm-salesdocument
                              salesitemnumber = ls_sales_itm-salesitemnumber ) TO mapped-salesorderitm.
            ENDIF.
       ENDIF.
     ENDLOOP.
   ENDLOOP.
 ENDMETHOD.
ENDCLASS.
