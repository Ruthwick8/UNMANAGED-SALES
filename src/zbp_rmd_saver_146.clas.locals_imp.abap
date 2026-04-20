CLASS lsc_ZRMD_SALES_I DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS finalize REDEFINITION.
   METHODS check_before_save REDEFINITION.
   METHODS save REDEFINITION.
   METHODS cleanup REDEFINITION.
   METHODS cleanup_finalize REDEFINITION.
ENDCLASS.
CLASS lsc_zrmd_sales_i IMPLEMENTATION.
 METHOD finalize.
 ENDMETHOD.
 METHOD check_before_save.
 ENDMETHOD.
 METHOD save.
   " Retrieve data from Buffer
   DATA(lo_util) = zcl_rmd_util_146=>get_instance( ).
   lo_util->get_hdr_value( IMPORTING ex_sales_hdr = DATA(ls_sales_hdr) ).
   lo_util->get_itm_value( IMPORTING ex_sales_itm = DATA(ls_sales_itm) ).
   lo_util->get_hdr_t_deletion( IMPORTING ex_sales_docs = DATA(lt_sales_hdr_del) ).
   lo_util->get_itm_t_deletion( IMPORTING ex_sales_info = DATA(lt_sales_itm_del) ).
   lo_util->get_deletion_flags( IMPORTING ex_so_hdr_del = DATA(lv_so_hdr_del) ).
   " 1. Save/Update Header
   IF ls_sales_hdr IS NOT INITIAL.
     MODIFY zrmd_header FROM @ls_sales_hdr.
   ENDIF.
   " 2. Save/Update Item
   IF ls_sales_itm IS NOT INITIAL.
     MODIFY zrmd_itm FROM @ls_sales_itm.
   ENDIF.
   " 3. Handle Deletions
   IF lv_so_hdr_del = abap_true.
     " Delete full header and associated items
     LOOP AT lt_sales_hdr_del INTO DATA(ls_del_hdr).
       DELETE FROM zrmd_header WHERE salesdocument = @ls_del_hdr-salesdocument.
       DELETE FROM zrmd_itm WHERE salesdocument = @ls_del_hdr-salesdocument.
     ENDLOOP.
   ELSE.


     " Delete individual items
     LOOP AT lt_sales_itm_del INTO DATA(ls_del_itm).
       DELETE FROM zrmd_itm WHERE salesdocument = @ls_del_itm-salesdocument
                              AND salesitemnumber = @ls_del_itm-salesitemnumber.
     ENDLOOP.
   ENDIF.
 ENDMETHOD.
 METHOD cleanup.
   zcl_rmd_util_146=>get_instance( )->cleanup_buffer( ).
 ENDMETHOD.
 METHOD cleanup_finalize.
 ENDMETHOD.
ENDCLASS.
