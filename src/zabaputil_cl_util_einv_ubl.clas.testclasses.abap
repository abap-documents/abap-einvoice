CLASS ltcl_ubl DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS write_invoice           FOR TESTING.
    METHODS write_credit_note       FOR TESTING.
    METHODS write_note_subject      FOR TESTING.
    METHODS write_creditor_id       FOR TESTING.
    METHODS write_zugferd_profile   FOR TESTING.
    METHODS write_unknown_type_code FOR TESTING.
    METHODS tax_point_codes         FOR TESTING.

    "! An invoice XRechnung accepts: the fields it asks for and one line
    CLASS-METHODS minimal
      RETURNING
        VALUE(result) TYPE zabaputil_cl_util_einv=>ty_s_invoice.

    "! The XML of an invoice as text
    CLASS-METHODS xml
      IMPORTING
        invoice       TYPE zabaputil_cl_util_einv=>ty_s_invoice
        profile       TYPE string DEFAULT zabaputil_cl_util_einv=>profiles-xrechnung
      RETURNING
        VALUE(result) TYPE string.

    "! True when write( ) raises
    CLASS-METHODS raises
      IMPORTING
        invoice       TYPE zabaputil_cl_util_einv=>ty_s_invoice
        profile       TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

ENDCLASS.


CLASS ltcl_ubl IMPLEMENTATION.

  METHOD minimal.

    result = VALUE #(
      number          = `RE-2027-0001`
      issue_date      = `20270115`
      type_code       = zabaputil_cl_util_einv=>type_codes-invoice
      currency        = `EUR`
      due_date        = `20270214`
      buyer_reference = `04011000-12345-34`
      seller          = VALUE #(
        name               = `ACME GmbH`
        vat_id             = `DE123456789`
        electronic_address = VALUE #( id = `invoice@acme.example` scheme = `EM` )
        address            = VALUE #( line1 = `Example Street 1` city = `Berlin` post_code = `10115` country = `DE` )
        contact            = VALUE #( name = `Accounts receivable` phone = `+49 30 1234567`
                                      email = `ar@acme.example` ) )
      buyer           = VALUE #(
        name               = `Example AG`
        electronic_address = VALUE #( id = `invoices@example.example` scheme = `EM` )
        address            = VALUE #( line1 = `Sample Road 2` city = `Hamburg` post_code = `20095` country = `DE` ) )
      delivery        = VALUE #( date = `20270110` )
      payment         = VALUE #( means_code = `58`
                                 t_account  = VALUE #( ( id = `DE91100000000123456789` ) )
                                 terms      = `Payable within 30 days net` )
      totals          = VALUE #( line_total = `1200.00` net_total = `1200.00` vat_total = `228.00`
                                 gross_total = `1428.00` due = `1428.00` )
      t_vat           = VALUE #( ( taxable_amount = `1200.00` tax_amount = `228.00` category = `S` rate = 19 ) )
      t_line          = VALUE #( ( id = `1` name = `Pump` quantity = 12 unit = `C62` net_price = `100.00`
                                   net_amount = `1200.00` vat_category = `S` vat_rate = 19 ) ) ).

  ENDMETHOD.

  METHOD xml.

    result = zabaputil_cl_util_einv_context=>conv_get_string_by_xstring(
                 zabaputil_cl_util_einv_ubl=>write( invoice = invoice
                                                    profile = profile ) ).

  ENDMETHOD.

  METHOD raises.

    TRY.
        zabaputil_cl_util_einv_ubl=>write( invoice = invoice
                                           profile = profile ).
      CATCH zabaputil_cx_util_einv_error.
        result = abap_true.
    ENDTRY.

  ENDMETHOD.

  METHOD write_invoice.

    DATA(lv_xml) = xml( minimal( ) ).

    cl_abap_unit_assert=>assert_char_cp(
        exp = `*<Invoice xmlns="urn:oasis:names:specification:ubl:schema:xsd:Invoice-2"*`
        act = lv_xml ).
    cl_abap_unit_assert=>assert_char_cp(
        exp = `*<cbc:CustomizationID>urn:cen.eu:en16931:2017##compliant##urn:xeinkauf.de:kosit:xrechnung_3.0<*`
        act = lv_xml ).
    cl_abap_unit_assert=>assert_char_cp( exp = `*<cbc:IssueDate>2027-01-15</cbc:IssueDate>*`
                                         act = lv_xml ).
    cl_abap_unit_assert=>assert_char_cp( exp = `*<cbc:DueDate>2027-02-14</cbc:DueDate>*`
                                         act = lv_xml ).
    cl_abap_unit_assert=>assert_char_cp( exp = `*<cbc:InvoicedQuantity unitCode="C62">12</cbc:InvoicedQuantity>*`
                                         act = lv_xml ).
    cl_abap_unit_assert=>assert_char_cp( exp = `*<cbc:PayableAmount currencyID="EUR">1428.00</cbc:PayableAmount>*`
                                         act = lv_xml ).

  ENDMETHOD.

  METHOD write_credit_note.

    DATA(ls_invoice) = minimal( ).
    ls_invoice-type_code = zabaputil_cl_util_einv=>type_codes-credit_note.
    ls_invoice-project_ref = `PRJ-7`.

    DATA(lv_xml) = xml( ls_invoice ).

    cl_abap_unit_assert=>assert_char_cp(
        exp = `*<CreditNote xmlns="urn:oasis:names:specification:ubl:schema:xsd:CreditNote-2"*`
        act = lv_xml ).
    cl_abap_unit_assert=>assert_char_cp( exp = `*<cbc:CreditNoteTypeCode>381</cbc:CreditNoteTypeCode>*`
                                         act = lv_xml ).
    cl_abap_unit_assert=>assert_char_cp( exp = `*<cac:CreditNoteLine>*<cbc:CreditedQuantity unitCode="C62">12<*`
                                         act = lv_xml ).
    " a credit note carries the due date in the payment means, the project as a document of type 50
    cl_abap_unit_assert=>assert_char_cp( exp = `*<cbc:PaymentDueDate>2027-02-14</cbc:PaymentDueDate>*`
                                         act = lv_xml ).
    cl_abap_unit_assert=>assert_char_cp( exp = `*<cbc:ID>PRJ-7</cbc:ID>*<cbc:DocumentTypeCode>50<*`
                                         act = lv_xml ).
    cl_abap_unit_assert=>assert_false( xsdbool( lv_xml CS `<cbc:DueDate>` ) ).

  ENDMETHOD.

  METHOD write_note_subject.

    DATA(ls_invoice) = minimal( ).
    ls_invoice-t_note = VALUE #( ( subject_code = `AAI` text = `Thank you` ) ( text = `Plain` ) ).

    DATA(lv_xml) = xml( ls_invoice ).

    cl_abap_unit_assert=>assert_char_cp( exp = `*<cbc:Note>##AAI##Thank you</cbc:Note>*<cbc:Note>Plain</cbc:Note>*`
                                         act = lv_xml ).

  ENDMETHOD.

  METHOD write_creditor_id.

    DATA(ls_invoice) = minimal( ).
    ls_invoice-payment-mandate-creditor_id = `DE98ZZZ09999999999`.

    cl_abap_unit_assert=>assert_char_cp(
        exp = `*<cac:AccountingSupplierParty>*<cbc:ID schemeID="SEPA">DE98ZZZ09999999999<*<cac:AccountingCustomerParty>*`
        act = xml( ls_invoice ) ).

    " with a payee it is the payee's
    ls_invoice-payee-name = `Example Factoring GmbH`.
    cl_abap_unit_assert=>assert_char_cp(
        exp = `*<cac:PayeeParty>*<cbc:ID schemeID="SEPA">DE98ZZZ09999999999<*</cac:PayeeParty>*`
        act = xml( ls_invoice ) ).

  ENDMETHOD.

  METHOD write_zugferd_profile.

    cl_abap_unit_assert=>assert_true( raises( invoice = minimal( )
                                              profile = `BASIC` ) ).
    cl_abap_unit_assert=>assert_true( raises( invoice = minimal( )
                                              profile = `EXTENDED` ) ).
    cl_abap_unit_assert=>assert_false( raises( invoice = minimal( )
                                               profile = zabaputil_cl_util_einv=>profiles-en16931 ) ).

  ENDMETHOD.

  METHOD write_unknown_type_code.

    DATA(ls_invoice) = minimal( ).
    ls_invoice-type_code = `326`.

    cl_abap_unit_assert=>assert_true( raises( invoice = ls_invoice
                                              profile = zabaputil_cl_util_einv=>profiles-en16931 ) ).

  ENDMETHOD.

  METHOD tax_point_codes.

    cl_abap_unit_assert=>assert_equals( exp = `3`
                                        act = zabaputil_cl_util_einv_ubl=>tax_point_code_ubl( `5` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `35`
                                        act = zabaputil_cl_util_einv_ubl=>tax_point_code_ubl( `29` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `432`
                                        act = zabaputil_cl_util_einv_ubl=>tax_point_code_ubl( `72` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `72`
                                        act = zabaputil_cl_util_einv_ubl=>tax_point_code_cii( `432` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `X`
                                        act = zabaputil_cl_util_einv_ubl=>tax_point_code_cii( `X` ) ).

  ENDMETHOD.

ENDCLASS.
