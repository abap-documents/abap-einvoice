CLASS ltcl_einv DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS product FOR TESTING.

ENDCLASS.


CLASS ltcl_einv IMPLEMENTATION.

  METHOD product.

    cl_abap_unit_assert=>assert_equals( exp = `abap-einvoice`
                                        act = zabaputil_cl_util_einv=>product ).

  ENDMETHOD.

ENDCLASS.
