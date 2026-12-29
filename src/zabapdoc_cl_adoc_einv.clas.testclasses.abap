CLASS ltcl_einv DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    TYPES ty_s_invoice_alias TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.

    METHODS product            FOR TESTING.
    METHODS model_full_invoice FOR TESTING.
    METHODS model_amount_types FOR TESTING.
    METHODS finding_types      FOR TESTING.
    METHODS write_cii          FOR TESTING.
    METHODS write_ubl          FOR TESTING.
    METHODS write_unknown_syntax FOR TESTING.
    METHODS write_unknown_profile FOR TESTING.

    METHODS calculate_half_cent        FOR TESTING.
    METHODS calculate_rounds_once      FOR TESTING.
    METHODS calculate_vat_rates        FOR TESTING.
    METHODS calculate_document_charges FOR TESTING.
    METHODS calculate_prepaid          FOR TESTING.
    METHODS read_cii                   FOR TESTING.
    METHODS round_trip_full_invoice    FOR TESTING.
    METHODS read_ubl                   FOR TESTING.
    METHODS both_syntaxes              FOR TESTING.
    METHODS decimals                   FOR TESTING.
    METHODS validate_valid             FOR TESTING.
    METHODS validate_profiles          FOR TESTING.
    METHODS validate_decimals          FOR TESTING.
    METHODS validate_values_on_own_lines FOR TESTING.
    METHODS validate_blank_name        FOR TESTING.
    METHODS validate_blank_behind_amount FOR TESTING.
    METHODS validate_impossible_date   FOR TESTING.
    METHODS validate_no_number         FOR TESTING.
    METHODS validate_missing_numbers   FOR TESTING.
    METHODS validate_missing_in_minimum FOR TESTING.
    METHODS validate_type_code_of_root FOR TESTING.
    METHODS validate_vatex_lower_case  FOR TESTING.
    METHODS validate_same_tax_currency FOR TESTING.
    METHODS write_document_types       FOR TESTING.
    METHODS validate_no_specification FOR TESTING.
    METHODS validate_card_number FOR TESTING.
    METHODS validate_invoice_profiles  FOR TESTING.
    METHODS validate_zugferd_subsets   FOR TESTING.
    METHODS validate_rounding_in_basic FOR TESTING.
    METHODS validate_no_vat_scheme     FOR TESTING.
    METHODS validate_amount_currency   FOR TESTING.
    METHODS validate_empty_period      FOR TESTING.
    METHODS validate_date_format       FOR TESTING.
    METHODS validate_second_means      FOR TESTING.
    METHODS validate_credit_due_date   FOR TESTING.
    METHODS validate_extended          FOR TESTING.
    METHODS readme_example             FOR TESTING.

    "! An invoice XRechnung accepts
    CLASS-METHODS xrechnung_invoice
      RETURNING
        VALUE(result) TYPE ty_s_invoice_alias.

    "! The rules, each with its severity, validate( ) finds in the XML of the invoice after a
    "! text was replaced: `BR-01:ERROR BR-02:WARNING`; fails when the text is not there
    CLASS-METHODS rules_after
      IMPORTING
        invoice       TYPE ty_s_invoice_alias
        syntax        TYPE string
        profile       TYPE string DEFAULT `EN 16931`
        sub           TYPE string
        with          TYPE string
        occ           TYPE i DEFAULT 1
      RETURNING
        VALUE(result) TYPE string.

    "! The XML with a third decimal behind every amount written with two
    CLASS-METHODS third_decimal
      IMPORTING
        xml           TYPE xstring
      RETURNING
        VALUE(result) TYPE xstring.
    METHODS read_other_root_raises     FOR TESTING.

    "! True when read( ) raises for the text
    CLASS-METHODS read_raises
      IMPORTING
        xml           TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! True when write( ) raises for these parameters
    CLASS-METHODS raises
      IMPORTING
        syntax        TYPE string
        profile       TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! An invoice with every field of the model filled
    CLASS-METHODS full_invoice
      RETURNING
        VALUE(result) TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.

ENDCLASS.


CLASS ltcl_einv IMPLEMENTATION.

  METHOD product.

    cl_abap_unit_assert=>assert_equals( exp = `abap-einvoice`
                                        act = zabapdoc_cl_adoc_einv=>product ).

  ENDMETHOD.

  METHOD full_invoice.

    result = VALUE #(
      number               = `RE-2027-0001`
      issue_date           = `20270115`
      type_code            = `380`
      currency             = `EUR`
      tax_currency         = `EUR`
      tax_point_date       = `20270115`
      tax_point_code       = `5`
      due_date             = `20270214`
      buyer_reference      = `04011000-12345-34`
      project_ref          = `PRJ-7`
      contract_ref         = `CON-2026-17`
      order_ref            = `PO-4711`
      sales_order_ref      = `SO-0815`
      receiving_advice_ref = `RA-1`
      despatch_advice_ref  = `DA-1`
      tender_ref           = `LOT-3`
      object_id            = VALUE #( id = `OBJ-9` scheme = `AAA` )
      accounting_ref       = `4711-0001`
      t_note               = VALUE #( ( subject_code = `AAI` text = `Thank you for your order.` )
                                      ( subject_code = `REG` text = `ACME GmbH, Example Street 1` ) )
      business_process     = `urn:fdc:example.com:process:01`
      t_preceding          = VALUE #( ( number = `RE-2026-0099` issue_date = `20261201` ) )
      seller               = VALUE #(
        name               = `ACME GmbH`
        trading_name       = `ACME`
        t_id               = VALUE #( ( id = `4000001123452` scheme = `0088` ) )
        legal_id           = VALUE #( id = `HRB 12345` )
        vat_id             = `DE123456789`
        tax_id             = `201/113/40209`
        legal_info         = `Managing director: Example Person`
        electronic_address = VALUE #( id = `invoice@acme.example` scheme = `EM` )
        address            = VALUE #( line1 = `Example Street 1` line2 = `Building B` line3 = `Floor 3`
                                      city = `Berlin` post_code = `10115` subdivision = `BE` country = `DE` )
        contact            = VALUE #( name = `Accounts receivable` phone = `+49 30 1234567`
                                      email = `ar@acme.example` ) )
      buyer                = VALUE #(
        name               = `Example AG`
        trading_name       = `Example`
        t_id               = VALUE #( ( id = `B-100` ) )
        legal_id           = VALUE #( id = `HRB 54321` scheme = `0002` )
        vat_id             = `DE987654321`
        electronic_address = VALUE #( id = `invoices@example.example` scheme = `EM` )
        address            = VALUE #( line1 = `Sample Road 2` city = `Hamburg` post_code = `20095` country = `DE` )
        contact            = VALUE #( name = `Purchasing` phone = `+49 40 7654321` email = `buy@example.example` ) )
      payee                = VALUE #(
        name     = `Example Factoring GmbH`
        t_id     = VALUE #( ( id = `P-1` ) )
        legal_id = VALUE #( id = `HRB 999` ) )
      tax_representative   = VALUE #(
        name    = `Example Tax Representative`
        vat_id  = `DE111111111`
        address = VALUE #( line1 = `Tax Lane 3` city = `Munich` post_code = `80331` country = `DE` ) )
      delivery             = VALUE #(
        party_name  = `Example AG, warehouse`
        location_id = VALUE #( id = `4000001987658` scheme = `0088` )
        date        = `20270110`
        address     = VALUE #( line1 = `Dock 4` city = `Hamburg` post_code = `20097` country = `DE` ) )
      period_start         = `20270101`
      period_end           = `20270131`
      payment              = VALUE #(
        means_code = `58`
        means_text = `SEPA credit transfer`
        remittance = `RE-2027-0001`
        t_account  = VALUE #( ( id = `DE02120300000000202051` name = `ACME GmbH` provider_id = `BYLADEM1001` ) )
        card       = VALUE #( number = `1234` holder = `Example Person` )
        mandate    = VALUE #( id = `MANDATE-1` creditor_id = `DE98ZZZ09999999999`
                                      debited_account = `DE02500105170137075030` )
        terms      = `30 days net` )
      t_allowance_charge   = VALUE #( ( charge = abap_false amount = `10.00` base_amount = `1200.00` percent = 1
                                        vat_category = `S` vat_rate = 19 reason = `Discount` reason_code = `95` )
                                      ( charge = abap_true amount = `20.00` vat_category = `S` vat_rate = 19
                                        reason = `Freight` reason_code = `FC` ) )
      totals               = VALUE #( line_total = `1200.00` allowance_total = `10.00` charge_total = `20.00`
                                      net_total = `1210.00` vat_total = `229.90` vat_total_tax_currency = `229.90`
                                      gross_total = `1439.90` paid = `0.00` rounding = `0.00` due = `1439.90` )
      t_vat                = VALUE #( ( taxable_amount = `1210.00` tax_amount = `229.90` category = `S` rate = 19 ) )
      t_attachment         = VALUE #( ( id = `TS-1` description = `Timesheet` uri = `https://acme.example/ts/1`
                                        content = `25504446` mime_code = `application/pdf` filename = `ts.pdf` ) )
      t_line               = VALUE #( (
        id                  = `1`
        note                = `Spare part`
        object_id           = VALUE #( id = `OBJ-L1` scheme = `AAA` )
        quantity            = 12
        unit                = `C62`
        net_amount          = `1200.00`
        order_line_ref      = `10`
        accounting_ref      = `4711-0002`
        period_start        = `20270101`
        period_end          = `20270131`
        t_allowance_charge  = VALUE #( ( charge = abap_false amount = `0.00` base_amount = `1200.00` percent = 0
                                         reason = `None` reason_code = `95` ) )
        net_price           = `100.00`
        price_discount      = `5.00`
        gross_price         = `105.00`
        price_base_quantity = 1
        price_base_unit     = `C62`
        vat_category        = `S`
        vat_rate            = 19
        name                = `Pump`
        description         = `Centrifugal pump`
        seller_item_id      = `P-100`
        buyer_item_id       = `B-200`
        standard_id         = VALUE #( id = `4012345000009` scheme = `0160` )
        t_classification    = VALUE #( ( id = `42121500` scheme = `MP` version = `25` ) )
        origin_country      = `DE`
        t_attribute         = VALUE #( ( name = `Colour` value = `Blue` ) ) ) ) ).

  ENDMETHOD.

  METHOD model_full_invoice.

    DATA(ls_invoice) = full_invoice( ).

    cl_abap_unit_assert=>assert_equals( exp = `RE-2027-0001`
                                        act = ls_invoice-number ).
    cl_abap_unit_assert=>assert_equals( exp = `ACME GmbH`
                                        act = ls_invoice-seller-name ).
    cl_abap_unit_assert=>assert_equals( exp = `DE`
                                        act = ls_invoice-seller-address-country ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( ls_invoice-t_line ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Pump`
                                        act = ls_invoice-t_line[ 1 ]-name ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( ls_invoice-t_allowance_charge ) ).
    cl_abap_unit_assert=>assert_equals( exp = `1439.90`
                                        act = ls_invoice-totals-due ).

  ENDMETHOD.

  METHOD model_amount_types.

    DATA lv_amount   TYPE zabapdoc_cl_adoc_einv=>ty_amount.
    DATA lv_quantity TYPE zabapdoc_cl_adoc_einv=>ty_quantity.
    DATA lv_price    TYPE zabapdoc_cl_adoc_einv=>ty_price.

    lv_amount = `1234.565`.
    lv_quantity = `1.123456`.
    lv_price = `0.000001`.

    " an amount holds 2 decimals and rounds half up, a quantity and a price hold 6
    cl_abap_unit_assert=>assert_equals( exp = `1234.57`
                                        act = lv_amount ).
    cl_abap_unit_assert=>assert_equals( exp = `1.123456`
                                        act = lv_quantity ).
    cl_abap_unit_assert=>assert_equals( exp = `0.000001`
                                        act = lv_price ).

  ENDMETHOD.

  METHOD finding_types.

    DATA(lt_finding) = VALUE zabapdoc_cl_adoc_einv=>ty_t_finding(
      ( rule = `BR-01` severity = zabapdoc_cl_adoc_einv=>severity-error term = `BT-24`
        path = `SPECIFICATION_ID` text = `The specification identifier is missing.` )
      ( rule = `BR-DE-1` severity = zabapdoc_cl_adoc_einv=>severity-warning term = `BG-16`
        path = `PAYMENT` text = `Example warning.` ) ).

    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_finding ) ).
    cl_abap_unit_assert=>assert_equals( exp = `ERROR`
                                        act = lt_finding[ 1 ]-severity ).
    cl_abap_unit_assert=>assert_equals( exp = `WARNING`
                                        act = lt_finding[ 2 ]-severity ).
    cl_abap_unit_assert=>assert_differs( exp = zabapdoc_cl_adoc_einv=>severity-error
                                         act = zabapdoc_cl_adoc_einv=>severity-warning ).

  ENDMETHOD.

  METHOD write_cii.

    DATA(ls_invoice) = full_invoice( ).

    DATA(lv_xml) = zabapdoc_cl_adoc_einv=>write( invoice = ls_invoice
                                                 syntax  = `cii`
                                                 profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung ).

    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_einv_cii=>write(
                                                  invoice = ls_invoice
                                                  profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung )
                                        act = lv_xml ).
    " CII is the default syntax
    cl_abap_unit_assert=>assert_equals( exp = lv_xml
                                        act = zabapdoc_cl_adoc_einv=>write( invoice = ls_invoice
                                                                            profile = `XRECHNUNG` ) ).

  ENDMETHOD.

  METHOD raises.

    TRY.
        zabapdoc_cl_adoc_einv=>write( invoice = full_invoice( )
                                      syntax  = syntax
                                      profile = profile ).
      CATCH zabapdoc_cx_adoc_einv_error.
        result = abap_true.
    ENDTRY.

  ENDMETHOD.

  METHOD write_ubl.

    DATA(ls_invoice) = full_invoice( ).

    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_einv_ubl=>write(
                                                  invoice = ls_invoice
                                                  profile = zabapdoc_cl_adoc_einv=>profiles-en16931 )
                                        act = zabapdoc_cl_adoc_einv=>write(
                                                  invoice = ls_invoice
                                                  syntax  = `ubl`
                                                  profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ) ).

  ENDMETHOD.

  METHOD write_unknown_syntax.

    cl_abap_unit_assert=>assert_true( raises( syntax  = `EDIFACT`
                                              profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ) ).

  ENDMETHOD.

  METHOD write_unknown_profile.

    cl_abap_unit_assert=>assert_true( raises( syntax  = zabapdoc_cl_adoc_einv=>syntaxes-cii
                                              profile = `NONE` ) ).
    " the profiles of ZUGFeRD: CII only
    cl_abap_unit_assert=>assert_false( raises( syntax  = zabapdoc_cl_adoc_einv=>syntaxes-cii
                                               profile = zabapdoc_cl_adoc_einv=>profiles-basic ) ).
    cl_abap_unit_assert=>assert_true( raises( syntax  = zabapdoc_cl_adoc_einv=>syntaxes-ubl
                                              profile = zabapdoc_cl_adoc_einv=>profiles-minimum ) ).
    cl_abap_unit_assert=>assert_false( raises( syntax  = zabapdoc_cl_adoc_einv=>syntaxes-cii
                                               profile = zabapdoc_cl_adoc_einv=>profiles-extended ) ).
    cl_abap_unit_assert=>assert_true( raises( syntax  = zabapdoc_cl_adoc_einv=>syntaxes-ubl
                                              profile = zabapdoc_cl_adoc_einv=>profiles-extended ) ).
    cl_abap_unit_assert=>assert_true( raises( syntax  = zabapdoc_cl_adoc_einv=>syntaxes-ubl
                                              profile = `NONE` ) ).
    cl_abap_unit_assert=>assert_false( raises( syntax  = zabapdoc_cl_adoc_einv=>syntaxes-cii
                                               profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ) ).

  ENDMETHOD.

  METHOD calculate_half_cent.

    DATA(ls_invoice) = zabapdoc_cl_adoc_einv=>calculate( VALUE #(
      t_line = VALUE #(
        " 1 x 0.125 = 0.125: half a cent, up
        ( id = `1` quantity = 1 net_price = `0.125` vat_category = `S` vat_rate = 19 )
        " -1 x 0.125: half a cent, away from zero
        ( id = `2` quantity = -1 net_price = `0.125` vat_category = `S` vat_rate = 19 )
        " 3 x 1.115 / 2 = 1.6725, the gross price less the discount gives the net price
        ( id = `3` quantity = 3 gross_price = `1.215` price_discount = `0.1` price_base_quantity = 2
          vat_category = `S` vat_rate = 7 )
        " 0.50 at 19 % = 0.095 VAT: half a cent, up
        ( id = `4` quantity = 1 net_price = `0.50` vat_category = `S` vat_rate = 16 ) ) ) ).

    cl_abap_unit_assert=>assert_equals( exp = `0.13`
                                        act = ls_invoice-t_line[ 1 ]-net_amount ).
    cl_abap_unit_assert=>assert_equals( exp = `-0.13`
                                        act = ls_invoice-t_line[ 2 ]-net_amount ).
    cl_abap_unit_assert=>assert_equals( exp = `1.115`
                                        act = ls_invoice-t_line[ 3 ]-net_price ).
    cl_abap_unit_assert=>assert_equals( exp = `1.67`
                                        act = ls_invoice-t_line[ 3 ]-net_amount ).
    " 0.13 - 0.13 = 0.00 at 19 %, 1.67 at 7 % = 0.1169, 0.50 at 16 % = 0.08
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( ls_invoice-t_vat ) ).
    cl_abap_unit_assert=>assert_equals( exp = `0.12`
                                        act = ls_invoice-t_vat[ 2 ]-tax_amount ).
    cl_abap_unit_assert=>assert_equals( exp = `0.08`
                                        act = ls_invoice-t_vat[ 3 ]-tax_amount ).

    ls_invoice = zabapdoc_cl_adoc_einv=>calculate( VALUE #(
      t_line = VALUE #( ( id = `1` quantity = 1 net_price = `0.50` vat_category = `S` vat_rate = 19 ) ) ) ).

    cl_abap_unit_assert=>assert_equals( exp = `0.10`
                                        act = ls_invoice-t_vat[ 1 ]-tax_amount ).
    cl_abap_unit_assert=>assert_equals( exp = `0.60`
                                        act = ls_invoice-totals-gross_total ).

  ENDMETHOD.

  METHOD calculate_vat_rates.

    DATA(ls_invoice) = zabapdoc_cl_adoc_einv=>calculate( VALUE #(
      t_line = VALUE #( ( id = `1` quantity = 1 net_price = `100.00` vat_category = `S` vat_rate = 19 )
                        ( id = `2` quantity = 3 net_price = `20.00` vat_category = `S` vat_rate = 7 )
                        ( id = `3` quantity = 1 net_price = `50.00` vat_category = `E` vat_rate = 0 )
                        ( id = `4` quantity = 2 net_price = `10.00` vat_category = `S` vat_rate = 19 ) )
      t_vat  = VALUE #( ( category = `E` rate = 0 exemption_reason = `Exempt training service` ) ) ) ).

    cl_abap_unit_assert=>assert_equals(
        exp = VALUE zabapdoc_cl_adoc_einv=>ty_t_vat(
                  ( taxable_amount = `120.00` tax_amount = `22.80` category = `S` rate = 19 )
                  ( taxable_amount = `60.00` tax_amount = `4.20` category = `S` rate = 7 )
                  ( taxable_amount = `50.00` tax_amount = `0.00` category = `E` rate = 0
                    exemption_reason = `Exempt training service` ) )
        act = ls_invoice-t_vat ).
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE zabapdoc_cl_adoc_einv=>ty_s_totals( line_total = `230.00` net_total = `230.00`
                                                         vat_total = `27.00` gross_total = `257.00`
                                                         due = `257.00` )
        act = ls_invoice-totals ).

  ENDMETHOD.

  METHOD calculate_document_charges.

    DATA(ls_invoice) = zabapdoc_cl_adoc_einv=>calculate( VALUE #(
      t_line             = VALUE #(
        ( id = `1` quantity = 10 net_price = `50.00` vat_category = `S` vat_rate = 19
          t_allowance_charge = VALUE #( ( charge = abap_false base_amount = `500.00` percent = 5 ) ) )
        ( id = `2` quantity = 2 net_price = `120.00` vat_category = `S` vat_rate = 19
          t_allowance_charge = VALUE #( ( charge = abap_true amount = `10.00` ) ) ) )
      t_allowance_charge = VALUE #(
        ( charge = abap_false base_amount = `725.00` percent = 10 vat_category = `S` vat_rate = 19 )
        ( charge = abap_true amount = `15.00` vat_category = `S` vat_rate = 19 ) ) ) ).

    cl_abap_unit_assert=>assert_equals( exp = `25.00`
                                        act = ls_invoice-t_line[ 1 ]-t_allowance_charge[ 1 ]-amount ).
    cl_abap_unit_assert=>assert_equals( exp = `475.00`
                                        act = ls_invoice-t_line[ 1 ]-net_amount ).
    cl_abap_unit_assert=>assert_equals( exp = `250.00`
                                        act = ls_invoice-t_line[ 2 ]-net_amount ).
    cl_abap_unit_assert=>assert_equals( exp = `72.50`
                                        act = ls_invoice-t_allowance_charge[ 1 ]-amount ).
    " 667.50 at 19 % = 126.825: half a cent, up
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE zabapdoc_cl_adoc_einv=>ty_t_vat(
                  ( taxable_amount = `667.50` tax_amount = `126.83` category = `S` rate = 19 ) )
        act = ls_invoice-t_vat ).
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE zabapdoc_cl_adoc_einv=>ty_s_totals( line_total = `725.00` allowance_total = `72.50`
                                                         charge_total = `15.00` net_total = `667.50`
                                                         vat_total = `126.83` gross_total = `794.33`
                                                         due = `794.33` )
        act = ls_invoice-totals ).

  ENDMETHOD.

  METHOD calculate_prepaid.

    DATA(ls_invoice) = zabapdoc_cl_adoc_einv=>calculate( VALUE #(
      t_line = VALUE #( ( id = `1` quantity = 12 net_price = `100.00` vat_category = `S` vat_rate = 19 ) )
      totals = VALUE #( paid = `500.00` rounding = `0.01` line_total = `999.99` ) ) ).

    cl_abap_unit_assert=>assert_equals(
        exp = VALUE zabapdoc_cl_adoc_einv=>ty_s_totals( line_total = `1200.00` net_total = `1200.00`
                                                         vat_total = `228.00` gross_total = `1428.00`
                                                         paid = `500.00` rounding = `0.01` due = `928.01` )
        act = ls_invoice-totals ).

  ENDMETHOD.

  METHOD read_cii.

    DATA(ls_invoice) = full_invoice( ).
    DATA(lv_xml) = zabapdoc_cl_adoc_einv=>write( invoice = ls_invoice
                                                 profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ).

    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_einv_cii=>read( lv_xml )
                                        act = zabapdoc_cl_adoc_einv=>read( lv_xml ) ).
    cl_abap_unit_assert=>assert_equals( exp = ls_invoice-number
                                        act = zabapdoc_cl_adoc_einv=>read( lv_xml )-number ).

  ENDMETHOD.

  METHOD read_raises.

    TRY.
        zabapdoc_cl_adoc_einv=>read( zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( xml ) ).
      CATCH zabapdoc_cx_adoc_einv_error.
        result = abap_true.
    ENDTRY.

  ENDMETHOD.

  METHOD read_ubl.

    DATA(lv_xml) = zabapdoc_cl_adoc_einv=>write( invoice = full_invoice( )
                                                 syntax  = zabapdoc_cl_adoc_einv=>syntaxes-ubl
                                                 profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ).

    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_einv_ubl=>read( lv_xml )
                                        act = zabapdoc_cl_adoc_einv=>read( lv_xml ) ).
    cl_abap_unit_assert=>assert_false( read_raises(
        `<CreditNote xmlns="urn:oasis:names:specification:ubl:schema:xsd:CreditNote-2"><ID>1</ID></CreditNote>` ) ).

  ENDMETHOD.

  METHOD both_syntaxes.

    " written as CII and read, written as UBL and read: the same data
    DATA(ls_invoice) = full_invoice( ).
    DO 2 TIMES.
      IF sy-index = 2.
        ls_invoice-type_code = zabapdoc_cl_adoc_einv=>type_codes-credit_note.
      ENDIF.
      cl_abap_unit_assert=>assert_equals(
          exp = zabapdoc_cl_adoc_einv=>read( zabapdoc_cl_adoc_einv=>write(
                                                  invoice = ls_invoice
                                                  syntax  = zabapdoc_cl_adoc_einv=>syntaxes-cii
                                                  profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung ) )
          act = zabapdoc_cl_adoc_einv=>read( zabapdoc_cl_adoc_einv=>write(
                                                  invoice = ls_invoice
                                                  syntax  = zabapdoc_cl_adoc_einv=>syntaxes-ubl
                                                  profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung ) )
          msg = ls_invoice-type_code ).
    ENDDO.

  ENDMETHOD.

  METHOD read_other_root_raises.

    cl_abap_unit_assert=>assert_true( read_raises( `<Order><ID>1</ID></Order>` ) ).

  ENDMETHOD.

  METHOD round_trip_full_invoice.

    DATA(ls_invoice) = full_invoice( ).

    DATA(ls_read) = zabapdoc_cl_adoc_einv=>read( zabapdoc_cl_adoc_einv=>write(
                                                      invoice = ls_invoice
                                                      profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ) ).

    " what the writer adds or leaves out: BT-24 of the profile; BT-111 is written only
    " when the VAT accounting currency differs from the invoice currency
    ls_invoice-specification_id = zabapdoc_cl_adoc_einv_cii=>guideline-en16931.
    CLEAR ls_invoice-totals-vat_total_tax_currency.
    cl_abap_unit_assert=>assert_equals( exp = ls_invoice
                                        act = ls_read ).
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv_cii=>skipped( ) ).

  ENDMETHOD.

  METHOD third_decimal.

    SPLIT zabapdoc_cl_adoc_einv_context=>conv_get_string_by_xstring( xml ) AT `<` INTO TABLE DATA(lt_part).
    LOOP AT lt_part REFERENCE INTO DATA(lr_part).
      DATA(lv_length) = strlen( lr_part->* ).
      IF     lv_length > 3
         AND substring( val = lr_part->* off = lv_length - 3 len = 1 ) = `.`
         AND substring( val = lr_part->* off = lv_length - 2 ) CO `0123456789`.
        lr_part->* = |{ lr_part->* }1|.
      ENDIF.
    ENDLOOP.
    result = zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( concat_lines_of( table = lt_part
                                                                                         sep   = `<` ) ).

  ENDMETHOD.

  METHOD decimals.

    " every amount the rules BR-DEC-* are about
    DATA(ls_invoice) = full_invoice( ).
    ls_invoice-tax_currency = `USD`.
    ls_invoice-totals-vat_total_tax_currency = `250.00`.
    ls_invoice-totals-paid = `1.00`.
    ls_invoice-totals-rounding = `0.01`.
    ls_invoice-t_allowance_charge[ 2 ]-base_amount = `200.00`.
    ASSIGN ls_invoice-t_line[ 1 ] TO FIELD-SYMBOL(<ls_line>).
    INSERT VALUE #( charge = abap_true amount = `5.00` base_amount = `50.00` reason = `Packing` )
           INTO TABLE <ls_line>-t_allowance_charge.
    DATA(lt_rule) = VALUE string_table( ( `BR-DEC-01` ) ( `BR-DEC-02` ) ( `BR-DEC-05` ) ( `BR-DEC-06` )
                                        ( `BR-DEC-09` ) ( `BR-DEC-10` ) ( `BR-DEC-11` ) ( `BR-DEC-12` )
                                        ( `BR-DEC-13` ) ( `BR-DEC-14` ) ( `BR-DEC-15` ) ( `BR-DEC-16` )
                                        ( `BR-DEC-17` ) ( `BR-DEC-18` ) ( `BR-DEC-19` ) ( `BR-DEC-20` )
                                        ( `BR-DEC-23` ) ( `BR-DEC-24` ) ( `BR-DEC-25` ) ( `BR-DEC-27` )
                                        ( `BR-DEC-28` ) ).

    DO 2 TIMES.
      DATA(lv_syntax) = COND string( WHEN sy-index = 1 THEN zabapdoc_cl_adoc_einv=>syntaxes-cii
                                     ELSE zabapdoc_cl_adoc_einv=>syntaxes-ubl ).
      DATA(lv_xml) = zabapdoc_cl_adoc_einv=>write( invoice = ls_invoice
                                                   syntax  = lv_syntax
                                                   profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ).

      " as written: 2 decimals, no finding
      zabapdoc_cl_adoc_einv=>read( lv_xml ).
      DATA(lt_finding) = COND zabapdoc_cl_adoc_einv=>ty_t_finding(
                           WHEN sy-index = 1 THEN zabapdoc_cl_adoc_einv_cii=>findings( )
                           ELSE zabapdoc_cl_adoc_einv_ubl=>findings( ) ).
      cl_abap_unit_assert=>assert_initial( act = lt_finding
                                           msg = lv_syntax ).

      " 3 decimals: every rule
      zabapdoc_cl_adoc_einv=>read( third_decimal( lv_xml ) ).
      lt_finding = COND #( WHEN lv_syntax = zabapdoc_cl_adoc_einv=>syntaxes-cii
                           THEN zabapdoc_cl_adoc_einv_cii=>findings( )
                           ELSE zabapdoc_cl_adoc_einv_ubl=>findings( ) ).
      LOOP AT lt_rule INTO DATA(lv_rule).
        cl_abap_unit_assert=>assert_true( act = xsdbool( line_exists( lt_finding[ rule = lv_rule ] ) )
                                          msg = |{ lv_syntax }: { lv_rule }| ).
      ENDLOOP.
    ENDDO.

  ENDMETHOD.

  METHOD xrechnung_invoice.

    result = VALUE #(
      number          = `RE-2027-0001`
      issue_date      = `20270115`
      type_code       = `380`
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
      t_line          = VALUE #( ( id = `1` name = `Pump` quantity = 12 unit = `C62` net_price = `100.00`
                                   vat_category = `S` vat_rate = 19 ) ) ).
    result = zabapdoc_cl_adoc_einv=>calculate( result ).

  ENDMETHOD.

  METHOD validate_valid.

    DO 2 TIMES.
      DATA(lv_xml) = zabapdoc_cl_adoc_einv=>write(
                         invoice = xrechnung_invoice( )
                         syntax  = COND #( WHEN sy-index = 1 THEN zabapdoc_cl_adoc_einv=>syntaxes-cii
                                           ELSE zabapdoc_cl_adoc_einv=>syntaxes-ubl )
                         profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung ).
      cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv=>validate( lv_xml ) ).
    ENDDO.

  ENDMETHOD.

  METHOD validate_profiles.

    DATA(ls_invoice) = xrechnung_invoice( ).
    CLEAR ls_invoice-buyer_reference.

    " an XRechnung: its own rules - BR-DE-15 asks for the buyer reference
    DATA(lt_finding) = zabapdoc_cl_adoc_einv=>validate( zabapdoc_cl_adoc_einv=>write(
                                                             invoice = ls_invoice
                                                             profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( line_exists( lt_finding[ rule = `BR-DE-15` ] ) ) ).

    " the same as EN 16931: no rule of XRechnung
    lt_finding = zabapdoc_cl_adoc_einv=>validate( zabapdoc_cl_adoc_einv=>write(
                                                       invoice = ls_invoice
                                                       profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ) ).
    cl_abap_unit_assert=>assert_initial( lt_finding ).

    " the profile given wins over BT-24
    lt_finding = zabapdoc_cl_adoc_einv=>validate(
                     xml     = zabapdoc_cl_adoc_einv=>write( invoice = ls_invoice
                                                             profile = zabapdoc_cl_adoc_einv=>profiles-en16931 )
                     profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung ).
    cl_abap_unit_assert=>assert_true( xsdbool( line_exists( lt_finding[ rule = `BR-DE-15` ] ) ) ).

  ENDMETHOD.

  METHOD validate_decimals.

    DATA(lv_xml) = zabapdoc_cl_adoc_einv_context=>conv_get_string_by_xstring(
                       zabapdoc_cl_adoc_einv=>write( invoice = xrechnung_invoice( )
                                                     profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung ) ).
    lv_xml = replace( val  = lv_xml
                      sub  = `<ram:DuePayableAmount>1428.00</ram:DuePayableAmount>`
                      with = `<ram:DuePayableAmount>1428.001</ram:DuePayableAmount>` ).

    DATA(lt_finding) = zabapdoc_cl_adoc_einv=>validate( zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( lv_xml ) ).

    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( lt_finding ) ).
    cl_abap_unit_assert=>assert_equals( exp = `BR-DEC-18`
                                        act = lt_finding[ 1 ]-rule ).

  ENDMETHOD.

  METHOD validate_values_on_own_lines.

    " a valid invoice with every code, identifier, quantity, rate, date and indicator on a
    " line of its own stays valid: the reference validators accept it, the rules of EN 16931
    " compare with normalize-space( ) - for an amount see validate_blank_behind_amount( ).
    " The line feed behind the discount line of the
    " payment terms (BR-DE-18) is part of the text and stays
    DATA(ls_invoice) = xrechnung_invoice( ).
    ls_invoice-payment-terms = |#SKONTO#TAGE=14#PROZENT=2.00#\n|.
    DO 2 TIMES.
      DATA(lv_xml) = zabapdoc_cl_adoc_einv_context=>conv_get_string_by_xstring(
                         zabapdoc_cl_adoc_einv=>write( invoice = ls_invoice
                                                       syntax  = COND #( WHEN sy-index = 1 THEN `CII` ELSE `UBL` )
                                                       profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung ) ).
      lv_xml = replace( val   = lv_xml
                        regex = `(<[a-z]+:[A-Za-z]*(Code|ID|Quantity|Percent|Numeric|Date|DateTimeString|Indicator)( [^>]*)?>)([^<>]+)</`
                        with  = |$1\n      $4\n    </|
                        occ   = 0 ).

      cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv=>validate( zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( lv_xml ) ) ).
    ENDDO.

  ENDMETHOD.

  METHOD validate_blank_name.

    " BR-06: an invoice shall contain the seller name (BT-27) - the rule of EN 16931
    " tests normalize-space( ) of it, so a name of white space only breaks it
    DATA(lv_xml) = zabapdoc_cl_adoc_einv_context=>conv_get_string_by_xstring(
                       zabapdoc_cl_adoc_einv=>write( invoice = xrechnung_invoice( )
                                                     profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung ) ).
    lv_xml = replace( val  = lv_xml
                      sub  = `<ram:Name>ACME GmbH</ram:Name>`
                      with = |<ram:Name> \n </ram:Name>| ).

    DATA(lt_finding) = zabapdoc_cl_adoc_einv=>validate( zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( lv_xml ) ).

    cl_abap_unit_assert=>assert_true( xsdbool( line_exists( lt_finding[ rule = `BR-06` ] ) ) ).

  ENDMETHOD.

  METHOD rules_after.

    DATA(lv_xml) = zabapdoc_cl_adoc_einv_context=>conv_get_string_by_xstring(
                       zabapdoc_cl_adoc_einv=>write( invoice = invoice
                                                     syntax  = syntax
                                                     profile = profile ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_xml CS sub )
                                      msg = |{ syntax }: { sub }| ).
    lv_xml = replace( val  = lv_xml
                      sub  = sub
                      with = with
                      occ  = occ ).
    LOOP AT zabapdoc_cl_adoc_einv=>validate( zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( lv_xml ) )
         INTO DATA(ls_finding).
      result = |{ result }{ COND string( WHEN result IS NOT INITIAL THEN ` ` ) }{ ls_finding-rule }:{ ls_finding-severity }|.
    ENDLOOP.

  ENDMETHOD.

  METHOD validate_blank_behind_amount.

    " BR-DEC-18 counts the characters behind the point, white space too: the reference
    " validators reject the amount, though it has 2 decimals - and it is read
    cl_abap_unit_assert=>assert_equals(
        exp = `BR-DEC-18:ERROR`
        act = rules_after( invoice = xrechnung_invoice( ) syntax = `CII`
                           sub = `<ram:DuePayableAmount>1428.00<` with = `<ram:DuePayableAmount>1428.00 <` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `BR-DEC-18:ERROR`
        act = rules_after( invoice = xrechnung_invoice( ) syntax = `UBL`
                           sub = `<cbc:PayableAmount currencyID="EUR">1428.00<`
                           with = |<cbc:PayableAmount currencyID="EUR">\n1428.00\n<| ) ).
    " BR-DEC-13 of CII compares the value of the VAT total
    cl_abap_unit_assert=>assert_equals(
        exp = ``
        act = rules_after( invoice = xrechnung_invoice( ) syntax = `CII`
                           sub = `<ram:TaxTotalAmount currencyID="EUR">228.00<`
                           with = `<ram:TaxTotalAmount currencyID="EUR">228.00 <` ) ).
    " in front of the number, or behind one decimal, it does not count
    cl_abap_unit_assert=>assert_equals(
        exp = ``
        act = rules_after( invoice = xrechnung_invoice( ) syntax = `CII`
                           sub = `<ram:DuePayableAmount>1428.00<` with = `<ram:DuePayableAmount>  1428.0 <` ) ).

  ENDMETHOD.

  METHOD validate_impossible_date.

    DATA(ls_invoice) = xrechnung_invoice( ).
    " no month 13: CII-DT-097 of the reference validators, in UBL the XML schema (xs:date)
    cl_abap_unit_assert=>assert_equals(
        exp = `CII-DT-097:ERROR`
        act = rules_after( invoice = ls_invoice syntax = `CII` sub = `20270214` with = `20271301` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `XML-SCHEMA:ERROR`
        act = rules_after( invoice = ls_invoice syntax = `UBL` sub = `2027-02-14` with = `2027-13-01` ) ).
    " an issue date that is none is no issue date
    cl_abap_unit_assert=>assert_equals(
        exp = `XML-SCHEMA:ERROR BR-03:ERROR`
        act = rules_after( invoice = ls_invoice syntax = `UBL` sub = `2027-01-15` with = `2027-00-15` ) ).
    " no 30 February: the pattern of CII-DT-097 lets it pass, the schema of UBL does not
    cl_abap_unit_assert=>assert_equals(
        exp = `CII-DT-097:WARNING`
        act = rules_after( invoice = ls_invoice syntax = `CII` sub = `20270214` with = `20270230` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `XML-SCHEMA:ERROR`
        act = rules_after( invoice = ls_invoice syntax = `UBL` sub = `2027-02-14` with = `2027-02-29` ) ).
    " the leap day
    cl_abap_unit_assert=>assert_equals(
        exp = ``
        act = rules_after( invoice = ls_invoice syntax = `UBL` sub = `2027-02-14` with = `2028-02-29` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = ``
        act = rules_after( invoice = ls_invoice syntax = `CII` sub = `20270214` with = `20280229` ) ).

  ENDMETHOD.

  METHOD validate_no_number.

    " a text where the schemas ask for a number
    cl_abap_unit_assert=>assert_equals(
        exp = `XML-SCHEMA:ERROR`
        act = rules_after( invoice = xrechnung_invoice( ) syntax = `CII`
                           sub  = `<ram:BilledQuantity unitCode="C62">12<`
                           with = `<ram:BilledQuantity unitCode="C62">twelve<` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `XML-SCHEMA:ERROR`
        act = rules_after( invoice = xrechnung_invoice( ) syntax = `UBL`
                           sub  = `<cbc:InvoicedQuantity unitCode="C62">12<`
                           with = `<cbc:InvoicedQuantity unitCode="C62"><` ) ).

  ENDMETHOD.

  METHOD validate_missing_numbers.

    TYPES: BEGIN OF ty_s_case,
             syntax TYPE string,
             sub    TYPE string,
             rule   TYPE string,
           END OF ty_s_case.
    DATA lt_case TYPE STANDARD TABLE OF ty_s_case WITH EMPTY KEY.

    " every number EN 16931 asks for, left out of the XML
    DATA(ls_invoice) = full_invoice( ).
    CLEAR ls_invoice-tax_currency.
    ls_invoice-t_line[ 1 ]-net_amount = `901.01`.
    ls_invoice-t_line[ 1 ]-net_price = `902`.
    ls_invoice-t_line[ 1 ]-quantity = 903.
    ls_invoice-t_line[ 1 ]-t_allowance_charge = VALUE #( ( charge = abap_false amount = `904.01` reason = `a` )
                                                         ( charge = abap_true  amount = `905.01` reason = `b` ) ).
    ls_invoice-t_allowance_charge = VALUE #(
      ( charge = abap_false amount = `906.01` reason = `c` vat_category = `S` vat_rate = 19 )
      ( charge = abap_true  amount = `907.01` reason = `d` vat_category = `S` vat_rate = 19 ) ).
    ls_invoice-t_vat = VALUE #( ( taxable_amount = `908.01` tax_amount = `909.01` category = `S` rate = `91.5` ) ).
    ls_invoice-totals = VALUE #( line_total = `910.01` net_total = `911.01` gross_total = `912.01` due = `913.01` ).
    lt_case = VALUE #(
      syntax = `CII`
      ( rule = `BR-12` sub = `<ram:LineTotalAmount>910.01</ram:LineTotalAmount>` )
      ( rule = `BR-13` sub = `<ram:TaxBasisTotalAmount>911.01</ram:TaxBasisTotalAmount>` )
      ( rule = `BR-14` sub = `<ram:GrandTotalAmount>912.01</ram:GrandTotalAmount>` )
      ( rule = `BR-15` sub = `<ram:DuePayableAmount>913.01</ram:DuePayableAmount>` )
      ( rule = `BR-22` sub = `<ram:BilledQuantity unitCode="C62">903</ram:BilledQuantity>` )
      ( rule = `BR-24` sub = `<ram:LineTotalAmount>901.01</ram:LineTotalAmount>` )
      ( rule = `BR-26` sub = `<ram:ChargeAmount>902</ram:ChargeAmount>` )
      ( rule = `BR-31` sub = `<ram:ActualAmount>906.01</ram:ActualAmount>` )
      ( rule = `BR-36` sub = `<ram:ActualAmount>907.01</ram:ActualAmount>` )
      ( rule = `BR-41` sub = `<ram:ActualAmount>904.01</ram:ActualAmount>` )
      ( rule = `BR-43` sub = `<ram:ActualAmount>905.01</ram:ActualAmount>` )
      ( rule = `BR-45` sub = `<ram:BasisAmount>908.01</ram:BasisAmount>` )
      ( rule = `BR-46` sub = `<ram:CalculatedAmount>909.01</ram:CalculatedAmount>` )
      ( rule = `BR-48` sub = `<ram:RateApplicablePercent>91.5</ram:RateApplicablePercent>` )
      syntax = `UBL`
      ( rule = `BR-12` sub = `<cbc:LineExtensionAmount currencyID="EUR">910.01</cbc:LineExtensionAmount>` )
      ( rule = `BR-13` sub = `<cbc:TaxExclusiveAmount currencyID="EUR">911.01</cbc:TaxExclusiveAmount>` )
      ( rule = `BR-14` sub = `<cbc:TaxInclusiveAmount currencyID="EUR">912.01</cbc:TaxInclusiveAmount>` )
      ( rule = `BR-15` sub = `<cbc:PayableAmount currencyID="EUR">913.01</cbc:PayableAmount>` )
      ( rule = `BR-22` sub = `<cbc:InvoicedQuantity unitCode="C62">903</cbc:InvoicedQuantity>` )
      ( rule = `BR-24` sub = `<cbc:LineExtensionAmount currencyID="EUR">901.01</cbc:LineExtensionAmount>` )
      ( rule = `BR-26` sub = `<cbc:PriceAmount currencyID="EUR">902</cbc:PriceAmount>` )
      ( rule = `BR-31` sub = `<cbc:Amount currencyID="EUR">906.01</cbc:Amount>` )
      ( rule = `BR-36` sub = `<cbc:Amount currencyID="EUR">907.01</cbc:Amount>` )
      ( rule = `BR-41` sub = `<cbc:Amount currencyID="EUR">904.01</cbc:Amount>` )
      ( rule = `BR-43` sub = `<cbc:Amount currencyID="EUR">905.01</cbc:Amount>` )
      ( rule = `BR-45` sub = `<cbc:TaxableAmount currencyID="EUR">908.01</cbc:TaxableAmount>` )
      ( rule = `BR-46` sub = `<cbc:TaxAmount currencyID="EUR">909.01</cbc:TaxAmount>` )
      ( rule = `BR-48` sub = `<cbc:Percent>91.5</cbc:Percent>` ) ).

    LOOP AT lt_case INTO DATA(ls_case).
      DATA(lv_rules) = rules_after( invoice = ls_invoice
                                    syntax  = ls_case-syntax
                                    sub     = ls_case-sub
                                    with    = `` ).
      cl_abap_unit_assert=>assert_true( act = xsdbool( lv_rules CS |{ ls_case-rule }:ERROR| )
                                        msg = |{ ls_case-syntax } { ls_case-rule }: { lv_rules }| ).
    ENDLOOP.

  ENDMETHOD.

  METHOD validate_missing_in_minimum.

    " MINIMUM has no place for the sum of the lines, and its own rules are not checked
    cl_abap_unit_assert=>assert_initial( rules_after( invoice = xrechnung_invoice( )
                                                      syntax  = `CII`
                                                      profile = zabapdoc_cl_adoc_einv=>profiles-minimum
                                                      sub     = `<ram:TypeCode>380<`
                                                      with    = `<ram:TypeCode>381<` ) ).

  ENDMETHOD.

  METHOD validate_type_code_of_root.

    DATA(ls_credit) = xrechnung_invoice( ).
    ls_credit-type_code = zabapdoc_cl_adoc_einv=>type_codes-credit_note.
    " UBL: the codes of a credit note in a CreditNote, the others in an Invoice; 81 in both
    cl_abap_unit_assert=>assert_equals(
        exp = `BR-CL-01:ERROR`
        act = rules_after( invoice = xrechnung_invoice( ) syntax = `UBL` sub = `InvoiceTypeCode>380` with = `InvoiceTypeCode>381` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `BR-CL-01:ERROR`
        act = rules_after( invoice = ls_credit syntax = `UBL` sub = `CreditNoteTypeCode>381` with = `CreditNoteTypeCode>380` ) ).
    cl_abap_unit_assert=>assert_initial(
        rules_after( invoice = xrechnung_invoice( ) syntax = `UBL` sub = `InvoiceTypeCode>380` with = `InvoiceTypeCode>81` ) ).
    cl_abap_unit_assert=>assert_initial(
        rules_after( invoice = ls_credit syntax = `UBL` sub = `CreditNoteTypeCode>381` with = `CreditNoteTypeCode>81` ) ).
    " a code of no list: once
    cl_abap_unit_assert=>assert_equals(
        exp = `BR-CL-01:ERROR`
        act = rules_after( invoice = ls_credit syntax = `UBL` sub = `CreditNoteTypeCode>381` with = `CreditNoteTypeCode>999` ) ).
    " CII has one root for both
    cl_abap_unit_assert=>assert_initial(
        rules_after( invoice = xrechnung_invoice( ) syntax = `CII` sub = `<ram:TypeCode>380<` with = `<ram:TypeCode>381<` ) ).

  ENDMETHOD.

  METHOD validate_vatex_lower_case.

    " BR-CL-22 compares the code of the exemption reason in upper case
    DATA(ls_invoice) = xrechnung_invoice( ).
    ls_invoice-t_line[ 1 ]-vat_category = `E`.
    ls_invoice-t_line[ 1 ]-vat_rate = 0.
    ls_invoice-t_vat = VALUE #( ( category = `E` exemption_code = `vatex-eu-132` ) ).
    ls_invoice = zabapdoc_cl_adoc_einv=>calculate( ls_invoice ).
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv=>validate_invoice(
                                             invoice = ls_invoice
                                             profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung ) ).

  ENDMETHOD.

  METHOD validate_same_tax_currency.

    " BR-53: in UBL the VAT total in the currency of the invoice is that in the same VAT
    " accounting currency too; the rule of CII wants the two currencies to differ
    cl_abap_unit_assert=>assert_initial(
        rules_after( invoice = xrechnung_invoice( ) syntax = `UBL`
                     sub  = `</cbc:DocumentCurrencyCode>`
                     with = `</cbc:DocumentCurrencyCode><cbc:TaxCurrencyCode>EUR</cbc:TaxCurrencyCode>` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `BR-53:ERROR`
        act = rules_after( invoice = xrechnung_invoice( ) syntax = `UBL`
                           sub  = `</cbc:DocumentCurrencyCode>`
                           with = `</cbc:DocumentCurrencyCode><cbc:TaxCurrencyCode>USD</cbc:TaxCurrencyCode>` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `BR-53:ERROR`
        act = rules_after( invoice = xrechnung_invoice( ) syntax = `CII`
                           sub  = `<ram:InvoiceCurrencyCode>`
                           with = `<ram:TaxCurrencyCode>EUR</ram:TaxCurrencyCode><ram:InvoiceCurrencyCode>` ) ).
    " XRechnung takes over the rule of Peppol that they differ
    cl_abap_unit_assert=>assert_equals(
        exp = `PEPPOL-EN16931-R005:ERROR`
        act = rules_after( invoice = xrechnung_invoice( ) syntax = `UBL` profile = `XRECHNUNG`
                           sub  = `</cbc:DocumentCurrencyCode>`
                           with = `</cbc:DocumentCurrencyCode><cbc:TaxCurrencyCode>EUR</cbc:TaxCurrencyCode>` ) ).

  ENDMETHOD.

  METHOD write_document_types.

    " a corrected and a self-billed invoice: an Invoice in UBL, read back as written
    DATA(ls_invoice) = xrechnung_invoice( ).
    ls_invoice-t_preceding = VALUE #( ( number = `RE-2027-0000` issue_date = `20270110` ) ).
    LOOP AT VALUE string_table( ( zabapdoc_cl_adoc_einv=>type_codes-corrected )
                                 ( zabapdoc_cl_adoc_einv=>type_codes-self_billed ) ) INTO ls_invoice-type_code.
      DO 2 TIMES.
        DATA(lv_xml) = zabapdoc_cl_adoc_einv=>write( invoice = ls_invoice
                                                     syntax  = COND #( WHEN sy-index = 1 THEN `CII` ELSE `UBL` )
                                                     profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung ).
        cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv=>validate( lv_xml ) ).
        cl_abap_unit_assert=>assert_equals( exp = ls_invoice-type_code
                                            act = zabapdoc_cl_adoc_einv=>read( lv_xml )-type_code ).
      ENDDO.
      cl_abap_unit_assert=>assert_true( xsdbool( zabapdoc_cl_adoc_einv_context=>conv_get_string_by_xstring( lv_xml )
                                                 CS |<cbc:InvoiceTypeCode>{ ls_invoice-type_code }<| ) ).
    ENDLOOP.

  ENDMETHOD.

  METHOD calculate_rounds_once.

    " 0.000001 x 4999.999999 = 0.004999999999, 0.099999 x 0.100001 / 2 = 0.0049999999995:
    " below half a cent, so nothing - rounded to 10 decimals first it would be half a cent
    DATA(ls_invoice) = zabapdoc_cl_adoc_einv=>calculate( VALUE #(
      t_line = VALUE #( vat_category = `S` vat_rate = 19
                        ( id = `1` quantity = `0.000001` net_price = `4999.999999` )
                        ( id = `2` quantity = `0.099999` net_price = `0.100001` price_base_quantity = 2 )
                        ( id = `3` quantity = `0.000001` net_price = `5000` ) ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `0.00`
                                        act = ls_invoice-t_line[ 1 ]-net_amount ).
    cl_abap_unit_assert=>assert_equals( exp = `0.00`
                                        act = ls_invoice-t_line[ 2 ]-net_amount ).
    cl_abap_unit_assert=>assert_equals( exp = `0.01`
                                        act = ls_invoice-t_line[ 3 ]-net_amount ).

  ENDMETHOD.

  METHOD validate_no_specification.

    " BR-01: a file without BT-24 breaks it - validate_invoice( ) fills an empty one, for
    " data not written yet, validate( ) must not
    DO 2 TIMES.
      DATA(lv_xml) = zabapdoc_cl_adoc_einv_context=>conv_get_string_by_xstring(
                         zabapdoc_cl_adoc_einv=>write( invoice = xrechnung_invoice( )
                                                       syntax  = COND #( WHEN sy-index = 1 THEN `CII` ELSE `UBL` )
                                                       profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung ) ).
      lv_xml = replace( val  = lv_xml
                        sub  = zabapdoc_cl_adoc_einv_cii=>guideline_id( zabapdoc_cl_adoc_einv=>profiles-xrechnung )
                        with = `` ).

      DATA(lt_finding) = zabapdoc_cl_adoc_einv=>validate( zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( lv_xml ) ).

      cl_abap_unit_assert=>assert_true( xsdbool( line_exists( lt_finding[ rule = `BR-01` ] ) ) ).
    ENDDO.

  ENDMETHOD.

  METHOD validate_card_number.

    " BR-51: a card number of more than 10 characters - the reference validators reject it
    " in CII (error) and warn in UBL. 6 + 4 digits are fine in both
    DATA(ls_invoice) = xrechnung_invoice( ).
    ls_invoice-payment = VALUE #( means_code = `54` terms = `Paid`
                                  card       = VALUE #( number = `4111111111111111` ) ).
    DATA(lt_finding) = zabapdoc_cl_adoc_einv=>validate( zabapdoc_cl_adoc_einv=>write(
                                                             invoice = ls_invoice
                                                             profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ) ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_einv=>severity-error
                                        act = lt_finding[ rule = `BR-51` ]-severity ).
    lt_finding = zabapdoc_cl_adoc_einv=>validate( zabapdoc_cl_adoc_einv=>write(
                                                       invoice = ls_invoice
                                                       syntax  = zabapdoc_cl_adoc_einv=>syntaxes-ubl
                                                       profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ) ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_einv=>severity-warning
                                        act = lt_finding[ rule = `BR-51` ]-severity ).

    ls_invoice-payment-card-number = `4111111111`.
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv=>validate( zabapdoc_cl_adoc_einv=>write(
                                                                               invoice = ls_invoice
                                                                               profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ) ) ).

  ENDMETHOD.

  METHOD validate_zugferd_subsets.

    DATA(ls_invoice) = xrechnung_invoice( ).

    " MINIMUM: no lines - each a warning, once; no rule of EN 16931
    DATA(lt_finding) = zabapdoc_cl_adoc_einv=>validate_invoice( invoice = ls_invoice
                                                                profile = zabapdoc_cl_adoc_einv=>profiles-minimum ).
    cl_abap_unit_assert=>assert_false( xsdbool( line_exists( lt_finding[ severity = zabapdoc_cl_adoc_einv=>severity-error ] ) ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( line_exists(
        lt_finding[ rule = `NOT-IN-PROFILE`
                    text = `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem has no place in the profile MINIMUM, it is left out` ] ) ) ).

    " the file read: BT-24 names the profile, the rules of EN 16931 are not checked - BR-16 would ask for a line
    DATA(lv_xml) = zabapdoc_cl_adoc_einv=>write( invoice = ls_invoice
                                                 profile = zabapdoc_cl_adoc_einv=>profiles-minimum ).
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv=>validate( lv_xml ) ).
    lt_finding = zabapdoc_cl_adoc_einv=>validate( xml      = lv_xml
                                                   profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ).
    cl_abap_unit_assert=>assert_true( xsdbool( line_exists( lt_finding[ rule = `BR-16` ] ) ) ).

    " BASIC WL: no lines either; BASIC: the rules of EN 16931
    lt_finding = zabapdoc_cl_adoc_einv=>validate_invoice( invoice = ls_invoice
                                                          profile = zabapdoc_cl_adoc_einv=>profiles-basic_wl ).
    cl_abap_unit_assert=>assert_true( xsdbool( line_exists( lt_finding[ rule = `NOT-IN-PROFILE` ] ) ) ).
    CLEAR ls_invoice-currency.
    lt_finding = zabapdoc_cl_adoc_einv=>validate_invoice( invoice = ls_invoice
                                                          profile = zabapdoc_cl_adoc_einv=>profiles-basic ).
    cl_abap_unit_assert=>assert_true( xsdbool( line_exists( lt_finding[ rule = `BR-05` ] ) ) ).

  ENDMETHOD.

  METHOD validate_rounding_in_basic.

    " BASIC and BASIC WL have no BT-114: the validators reject the amount due (BR-CO-16)
    DATA(ls_invoice) = xrechnung_invoice( ).
    ls_invoice-totals-rounding = `0.01`.
    ls_invoice = zabapdoc_cl_adoc_einv=>calculate( ls_invoice ).

    DATA(lt_profile) = VALUE string_table( ( `BASIC` ) ( `BASIC WL` ) ).
    LOOP AT lt_profile INTO DATA(lv_profile).
      DATA(lt_finding) = zabapdoc_cl_adoc_einv=>validate_invoice( invoice = ls_invoice
                                                                  profile = lv_profile ).
      DELETE lt_finding WHERE rule <> `BR-CO-16`.
      cl_abap_unit_assert=>assert_equals( exp = 1
                                          act = lines( lt_finding )
                                          msg = lv_profile ).
      cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_einv=>severity-error
                                          act = lt_finding[ 1 ]-severity ).
      " the file, which lacks the rounding amount
      lt_finding = zabapdoc_cl_adoc_einv=>validate( zabapdoc_cl_adoc_einv=>write( invoice = ls_invoice
                                                                                  profile = lv_profile ) ).
      DELETE lt_finding WHERE rule <> `BR-CO-16`.
      cl_abap_unit_assert=>assert_equals( exp = 1
                                          act = lines( lt_finding )
                                          msg = |the file, { lv_profile }| ).
    ENDLOOP.

    " EN 16931 has a place for it, and MINIMUM shows no paid amount at all
    lt_finding = zabapdoc_cl_adoc_einv=>validate_invoice( invoice = ls_invoice
                                                          profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ).
    cl_abap_unit_assert=>assert_false( xsdbool( line_exists( lt_finding[ rule = `BR-CO-16` ] ) ) ).
    lt_finding = zabapdoc_cl_adoc_einv=>validate_invoice( invoice = ls_invoice
                                                          profile = zabapdoc_cl_adoc_einv=>profiles-minimum ).
    cl_abap_unit_assert=>assert_false( xsdbool( line_exists( lt_finding[ rule = `BR-CO-16` ] ) ) ).

  ENDMETHOD.

  METHOD validate_no_vat_scheme.

    " for the rules a VAT category of another tax scheme is none
    DATA(ls_invoice) = xrechnung_invoice( ).
    ls_invoice-t_allowance_charge = VALUE #( ( amount = `10.00` vat_category = `S` vat_rate = 19 reason = `Discount` )
                                             ( charge = abap_true amount = `10.00` vat_category = `S` vat_rate = 19 reason = `Freight` ) ).
    DATA(lv_ubl) = rules_after( invoice = ls_invoice
                                syntax  = `UBL`
                                sub     = `<cbc:ID>VAT</cbc:ID>`
                                with    = `<cbc:ID>GST</cbc:ID>`
                                occ     = 0 ).
    DATA(lv_cii) = rules_after( invoice = ls_invoice
                                syntax  = `CII`
                                sub     = `<ram:TypeCode>VAT<`
                                with    = `<ram:TypeCode>GST<`
                                occ     = 0 ).
    DATA(lt_rule) = VALUE string_table( ( `BR-32` ) ( `BR-37` ) ( `BR-47` ) ( `BR-CO-04` ) ).
    LOOP AT lt_rule INTO DATA(lv_rule).
      cl_abap_unit_assert=>assert_true( act = xsdbool( lv_ubl CS |{ lv_rule }:ERROR| )
                                        msg = |UBL { lv_rule }: { lv_ubl }| ).
      cl_abap_unit_assert=>assert_true( act = xsdbool( lv_cii CS |{ lv_rule }:ERROR| )
                                        msg = |CII { lv_rule }: { lv_cii }| ).
    ENDLOOP.
    " the case of the letters does not matter
    cl_abap_unit_assert=>assert_initial( rules_after( invoice = xrechnung_invoice( )
                                                      syntax  = `UBL`
                                                      sub     = `<cbc:ID>VAT</cbc:ID>`
                                                      with    = `<cbc:ID> vat </cbc:ID>`
                                                      occ     = 0 ) ).

  ENDMETHOD.

  METHOD validate_amount_currency.

    cl_abap_unit_assert=>assert_equals( exp = `BR-CL-03:ERROR`
                                        act = rules_after( invoice = xrechnung_invoice( )
                                                           syntax  = `UBL`
                                                           sub     = `<cbc:PayableAmount currencyID="EUR">`
                                                           with    = `<cbc:PayableAmount currencyID="EURO">` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `BR-CL-03:ERROR`
                                        act = rules_after( invoice = xrechnung_invoice( )
                                                           syntax  = `UBL`
                                                           sub     = `<cbc:PriceAmount currencyID="EUR">`
                                                           with    = `<cbc:PriceAmount>` ) ).

  ENDMETHOD.

  METHOD validate_empty_period.

    DATA(ls_invoice) = xrechnung_invoice( ).
    ls_invoice-period_start = `20270101`.
    cl_abap_unit_assert=>assert_equals( exp = `BR-CO-19:ERROR`
                                        act = rules_after( invoice = ls_invoice
                                                           syntax  = `UBL`
                                                           sub     = `<cbc:StartDate>2027-01-01</cbc:StartDate>`
                                                           with    = `` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `BR-CO-19:ERROR`
        act = rules_after( invoice = ls_invoice
                           syntax  = `CII`
                           sub     = `<udt:DateTimeString format="102">20270101</udt:DateTimeString>`
                           with    = `` ) ).
    CLEAR ls_invoice-period_start.
    ls_invoice-t_line[ 1 ]-period_end = `20270131`.
    cl_abap_unit_assert=>assert_equals( exp = `BR-CO-20:ERROR`
                                        act = rules_after( invoice = ls_invoice
                                                           syntax  = `UBL`
                                                           sub     = `<cbc:EndDate>2027-01-31</cbc:EndDate>`
                                                           with    = `` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `BR-CO-20:ERROR`
        act = rules_after( invoice = ls_invoice
                           syntax  = `CII`
                           sub     = `<udt:DateTimeString format="102">20270131</udt:DateTimeString>`
                           with    = `` ) ).

    " a period with the code of the tax point date only is one
    CLEAR ls_invoice-t_line[ 1 ]-period_end.
    ls_invoice-tax_point_code = `72`.
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv=>validate( zabapdoc_cl_adoc_einv=>write(
                                             invoice = ls_invoice
                                             syntax  = zabapdoc_cl_adoc_einv=>syntaxes-ubl
                                             profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ) ) ).

  ENDMETHOD.

  METHOD validate_date_format.

    " BR-03 of CII takes a date of the format 102 only
    cl_abap_unit_assert=>assert_equals( exp = `BR-03:ERROR`
                                        act = rules_after( invoice = xrechnung_invoice( )
                                                           syntax  = `CII`
                                                           sub     = `format="102">20270115<`
                                                           with    = `format="610">20270115<` ) ).

  ENDMETHOD.

  METHOD validate_second_means.

    " the model has one payment means: another code is not lost without a word
    DATA(ls_invoice) = xrechnung_invoice( ).
    ls_invoice-payment-means_code = `58`.
    ls_invoice-payment-t_account = VALUE #( ( id = `DE91100000000123456789` ) ( id = `DE02120300000000202051` ) ).
    DATA(lv_xml) = zabapdoc_cl_adoc_einv_context=>conv_get_string_by_xstring( zabapdoc_cl_adoc_einv=>write(
                       invoice = ls_invoice
                       syntax  = zabapdoc_cl_adoc_einv=>syntaxes-ubl
                       profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ) ).
    lv_xml = replace( val  = lv_xml
                      sub  = `<cbc:PaymentMeansCode>58<`
                      with = `<cbc:PaymentMeansCode>30<`
                      occ  = 2 ).
    DATA(ls_read) = zabapdoc_cl_adoc_einv=>read( zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( lv_xml ) ).
    cl_abap_unit_assert=>assert_equals( exp = `58`
                                        act = ls_read-payment-means_code ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `/Invoice/PaymentMeans/PaymentMeansCode 30` ) )
                                        act = zabapdoc_cl_adoc_einv_ubl=>skipped( ) ).
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv_ubl=>findings( ) ).

    lv_xml = zabapdoc_cl_adoc_einv_context=>conv_get_string_by_xstring( zabapdoc_cl_adoc_einv=>write(
                 invoice = ls_invoice
                 syntax  = zabapdoc_cl_adoc_einv=>syntaxes-cii
                 profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ) ).
    lv_xml = replace( val  = lv_xml
                      sub  = `<ram:TypeCode>58<`
                      with = `<ram:TypeCode>XY<`
                      occ  = 2 ).
    DATA(lt_finding) = zabapdoc_cl_adoc_einv=>validate( zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( lv_xml ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( line_exists( lt_finding[ rule = `BR-CL-16` ] ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( zabapdoc_cl_adoc_einv_cii=>skipped( ) ) ).

  ENDMETHOD.

  METHOD validate_credit_due_date.

    " UBL has the due date of a credit note in the payment means only
    DATA(ls_invoice) = xrechnung_invoice( ).
    ls_invoice-type_code = zabapdoc_cl_adoc_einv=>type_codes-credit_note.
    CLEAR ls_invoice-payment.
    DATA(lv_xml) = zabapdoc_cl_adoc_einv=>write( invoice = ls_invoice
                                                 syntax  = zabapdoc_cl_adoc_einv=>syntaxes-ubl
                                                 profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ).
    DATA(ls_read) = zabapdoc_cl_adoc_einv=>read( lv_xml ).
    cl_abap_unit_assert=>assert_equals( exp = ls_invoice-due_date
                                        act = ls_read-due_date ).
    " 1: instrument not defined (UNTDID 4461)
    cl_abap_unit_assert=>assert_equals( exp = `1`
                                        act = ls_read-payment-means_code ).
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv=>validate( lv_xml ) ).

    " no due date: no payment means
    CLEAR ls_invoice-due_date.
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv=>read( zabapdoc_cl_adoc_einv=>write(
                                             invoice = ls_invoice
                                             syntax  = zabapdoc_cl_adoc_einv=>syntaxes-ubl
                                             profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ) )-payment ).

  ENDMETHOD.

  METHOD validate_extended.

    " EXTENDED: the rules of EN 16931, nothing left out; BT-24 of the file names the profile
    DATA(ls_invoice) = xrechnung_invoice( ).
    DATA(lv_xml) = zabapdoc_cl_adoc_einv=>write( invoice = ls_invoice
                                                 profile = zabapdoc_cl_adoc_einv=>profiles-extended ).
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv=>validate( lv_xml ) ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_einv_cii=>guideline-extended
                                        act = zabapdoc_cl_adoc_einv=>read( lv_xml )-specification_id ).
    CLEAR ls_invoice-currency.
    DATA(lt_finding) = zabapdoc_cl_adoc_einv=>validate_invoice( invoice = ls_invoice
                                                                profile = zabapdoc_cl_adoc_einv=>profiles-extended ).
    cl_abap_unit_assert=>assert_true( xsdbool( line_exists( lt_finding[ rule = `BR-05` ] ) ) ).
    cl_abap_unit_assert=>assert_false( xsdbool( line_exists( lt_finding[ rule = `NOT-IN-PROFILE` ] ) ) ).

  ENDMETHOD.

  METHOD readme_example.

    " the example of README.md, as it is there
    DATA(ls_invoice) = VALUE zabapdoc_cl_adoc_einv=>ty_s_invoice(
      number          = `RE-2027-0001`
      issue_date      = `20270115`
      type_code       = zabapdoc_cl_adoc_einv=>type_codes-invoice
      currency        = `EUR`
      due_date        = `20270214`
      buyer_reference = `04011000-12345-34`
      seller          = VALUE #( name               = `ACME GmbH`
                                 vat_id             = `DE123456789`
                                 electronic_address = VALUE #( id = `invoice@acme.example` scheme = `EM` )
                                 address            = VALUE #( line1 = `Example Street 1` city = `Berlin`
                                                               post_code = `10115` country = `DE` )
                                 contact            = VALUE #( name  = `Accounts receivable` phone = `+49 30 1234567`
                                                               email = `ar@acme.example` ) )
      buyer           = VALUE #( name               = `Example AG`
                                 electronic_address = VALUE #( id = `invoices@example.example` scheme = `EM` )
                                 address            = VALUE #( line1 = `Sample Road 2` city = `Hamburg`
                                                               post_code = `20095` country = `DE` ) )
      delivery        = VALUE #( date = `20270110` )
      payment         = VALUE #( means_code = `58`
                                 t_account  = VALUE #( ( id = `DE91100000000123456789` ) )
                                 terms      = `Payable within 30 days net` )
      t_line          = VALUE #( ( id = `1` name = `Pump` quantity = 12 unit = `C62` net_price = `100.00`
                                   vat_category = `S` vat_rate = 19 ) ) ).

    ls_invoice = zabapdoc_cl_adoc_einv=>calculate( ls_invoice ).

    DATA(lv_xml) = zabapdoc_cl_adoc_einv=>write( invoice = ls_invoice
                                                 syntax  = zabapdoc_cl_adoc_einv=>syntaxes-cii
                                                 profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung ).

    " what README says of it: the amounts, no finding, the same invoice read back
    cl_abap_unit_assert=>assert_equals( exp = VALUE zabapdoc_cl_adoc_einv=>ty_s_totals(
                                                  line_total = `1200.00` net_total = `1200.00` vat_total = `228.00`
                                                  gross_total = `1428.00` due = `1428.00` )
                                        act = ls_invoice-totals ).
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv=>validate( lv_xml ) ).
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv=>validate_invoice(
                                             invoice = ls_invoice
                                             profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung ) ).
    DATA(ls_read) = zabapdoc_cl_adoc_einv=>read( lv_xml ).
    cl_abap_unit_assert=>assert_equals( exp = ls_invoice-t_line
                                        act = ls_read-t_line ).

  ENDMETHOD.

  METHOD validate_invoice_profiles.

    DATA(ls_invoice) = xrechnung_invoice( ).
    ls_invoice-t_line[ 1 ]-unit = `PIECE`.

    " an empty BT-24 is the profile's
    DATA(lt_finding) = zabapdoc_cl_adoc_einv=>validate_invoice( invoice = ls_invoice
                                                                profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ).
    cl_abap_unit_assert=>assert_false( xsdbool( line_exists( lt_finding[ rule = `BR-01` ] ) ) ).
    " BR-CL-23 an error in EN 16931, a warning in XRechnung
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_einv=>severity-error
                                        act = lt_finding[ rule = `BR-CL-23` ]-severity ).
    lt_finding = zabapdoc_cl_adoc_einv=>validate_invoice( invoice = ls_invoice
                                                          profile = `xrechnung` ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_einv=>severity-warning
                                        act = lt_finding[ rule = `BR-CL-23` ]-severity ).

    TRY.
        zabapdoc_cl_adoc_einv=>validate_invoice( invoice = ls_invoice
                                                 profile = `NONE` ).
        cl_abap_unit_assert=>fail( `an unknown profile raises` ).
      CATCH zabapdoc_cx_adoc_einv_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

ENDCLASS.

CLASS ltcl_compare DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS compare FOR TESTING.
ENDCLASS.
CLASS ltcl_compare IMPLEMENTATION.
  METHOD compare.
    DATA(ls_reference) = zabapdoc_cl_adoc_einv_demo=>invoice( ).
    DATA(ls_document) = ls_reference.
    SORT ls_document-t_line BY id DESCENDING.
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv=>compare( expected = ls_reference actual = ls_document ) ).
    ls_document-t_line[ 1 ]-quantity = 777.
    ls_document-t_line[ 1 ]-net_price = 12.
    ls_document-t_line[ 1 ]-vat_rate = 23.
    DELETE ls_document-t_line INDEX 2.
    DATA(ls_duplicate) = ls_document-t_line[ 1 ].
    INSERT ls_duplicate INTO TABLE ls_document-t_line.
    INSERT VALUE #( id = `unknown` ) INTO TABLE ls_document-t_line.
    ls_document-currency = `USD`.
    ls_document-totals-due = 12.
    DATA(lt_finding) = zabapdoc_cl_adoc_einv=>compare( expected = ls_reference actual = ls_document ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_finding ) exp = 8 ).
    cl_abap_unit_assert=>assert_equals( act = lt_finding[ rule = `MISSING` ]-text exp = `Missing line` ).
  ENDMETHOD.
ENDCLASS.
