CLASS zcl_rmd_util_146 DEFINITION
 PUBLIC
 FINAL
 CREATE PUBLIC .
 PUBLIC SECTION.


   " Types for Header and Item
   TYPES: BEGIN OF ty_sales_hdr,
            salesdocument TYPE zsorder,
          END OF ty_sales_hdr.
   TYPES: BEGIN OF ty_sales_item,
            salesdocument   TYPE zsorder,
            salesitemnumber TYPE int2,
          END OF ty_sales_item.
   " Table Types
   TYPES: tt_sales_header TYPE STANDARD TABLE OF ty_sales_hdr WITH
DEFAULT KEY.
   TYPES: tt_sales_items  TYPE STANDARD TABLE OF ty_sales_item WITH
DEFAULT KEY.
   " Singleton Instance Access
   CLASS-METHODS get_instance
     RETURNING VALUE(ro_instance) TYPE REF TO zcl_rmd_util_146.
   " Buffer Methods for Header
   METHODS set_hdr_value
     IMPORTING im_sales_hdr TYPE zrmd_header
     EXPORTING ex_created   TYPE abap_boolean.
   METHODS get_hdr_value
     EXPORTING ex_sales_hdr TYPE zrmd_header.
   " Buffer Methods for Item
   METHODS set_itm_value
     IMPORTING im_sales_itm TYPE zrmd_itm
     EXPORTING ex_created   TYPE abap_boolean.
   METHODS get_itm_value
     EXPORTING ex_sales_itm TYPE zrmd_itm.
   " Buffer Methods for Deletion
   METHODS set_hdr_deletion_flag
     IMPORTING im_so_delete TYPE abap_boolean.
   METHODS get_deletion_flags
     EXPORTING ex_so_hdr_del TYPE abap_boolean.
   METHODS set_hdr_t_deletion
     IMPORTING im_sales_doc TYPE ty_sales_hdr.
   METHODS get_hdr_t_deletion
     EXPORTING ex_sales_docs TYPE tt_sales_header.


   METHODS set_itm_t_deletion
     IMPORTING im_sales_itm_info TYPE ty_sales_item.
   METHODS get_itm_t_deletion
     EXPORTING ex_sales_info TYPE tt_sales_items.
   METHODS cleanup_buffer.
 PROTECTED SECTION.
 PRIVATE SECTION.
   CLASS-DATA: go_instance TYPE REF TO zcl_rmd_util_146.
   " Buffer Variables
   DATA: ms_sales_hdr    TYPE zrmd_header,
         ms_sales_itm    TYPE zrmd_itm,
         mv_so_hdr_del   TYPE abap_boolean,
         mt_sales_header TYPE tt_sales_header,
         mt_sales_items  TYPE tt_sales_items.
ENDCLASS.
CLASS zcl_rmd_util_146 IMPLEMENTATION.
 METHOD get_instance.
   IF go_instance IS NOT BOUND.
     go_instance = NEW #( ).
   ENDIF.
   ro_instance = go_instance.
 ENDMETHOD.
 METHOD set_hdr_value.
   IF ms_sales_hdr-salesdocument IS INITIAL.
     ms_sales_hdr = im_sales_hdr.
     ex_created = abap_true.
   ELSE.
     ex_created = abap_false.
   ENDIF.
 ENDMETHOD.
 METHOD get_hdr_value.
   ex_sales_hdr = ms_sales_hdr.
 ENDMETHOD.
 METHOD set_itm_value.
   ms_sales_itm = im_sales_itm.
   ex_created = abap_true.
 ENDMETHOD.


 METHOD get_itm_value.
   ex_sales_itm = ms_sales_itm.
 ENDMETHOD.
 METHOD set_hdr_deletion_flag.
   mv_so_hdr_del = im_so_delete.
 ENDMETHOD.
 METHOD get_deletion_flags.
   ex_so_hdr_del = mv_so_hdr_del.
 ENDMETHOD.
 METHOD set_hdr_t_deletion.
   APPEND im_sales_doc TO mt_sales_header.
 ENDMETHOD.
 METHOD get_hdr_t_deletion.
   ex_sales_docs = mt_sales_header.
 ENDMETHOD.
 METHOD set_itm_t_deletion.
   APPEND im_sales_itm_info TO mt_sales_items.
 ENDMETHOD.
 METHOD get_itm_t_deletion.
   ex_sales_info = mt_sales_items.
 ENDMETHOD.
 METHOD cleanup_buffer.
   CLEAR: ms_sales_hdr, ms_sales_itm, mv_so_hdr_del, mt_sales_header,
mt_sales_items.
 ENDMETHOD.
ENDCLASS.
