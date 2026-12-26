"! The rules of EN 16931: an invoice that breaks none, and for every rule one that
"! breaks it
CLASS ltcl_rule DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PUBLIC SECTION.

    "! An invoice that breaks none of the rules: one line at 19 %, a credit transfer
    CLASS-METHODS valid
      RETURNING
        VALUE(result) TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.

  PRIVATE SECTION.
    METHODS valid_breaks_none  FOR TESTING.
    METHODS presence_document  FOR TESTING.
    METHODS presence_parties   FOR TESTING.
    METHODS presence_lines     FOR TESTING.
    METHODS presence_charges   FOR TESTING.
    METHODS presence_payment   FOR TESTING.
    METHODS presence_other     FOR TESTING.
    METHODS conditions         FOR TESTING.
    METHODS calculations       FOR TESTING.
    METHODS code_lists         FOR TESTING.
    METHODS graded             FOR TESTING.
    METHODS single_breakdown_row FOR TESTING.
    METHODS vat_s FOR TESTING.
    METHODS vat_z FOR TESTING.
    METHODS vat_e FOR TESTING.
    METHODS vat_ae FOR TESTING.
    METHODS vat_ic FOR TESTING.
    METHODS vat_g FOR TESTING.
    METHODS vat_o FOR TESTING.
    METHODS vat_af FOR TESTING.
    METHODS vat_ag FOR TESTING.
    METHODS vat_b FOR TESTING.

    "! The valid invoice with its line in another VAT category: a VAT breakdown, totals,
    "! the exemption reason and the parties the category asks for
    CLASS-METHODS of_category
      IMPORTING
        category      TYPE string
        rate          TYPE zabapdoc_cl_adoc_einv=>ty_percent
      RETURNING
        VALUE(result) TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.

    "! The invoice breaks the rule - and that rule is reported
    CLASS-METHODS assert_breaks
      IMPORTING
        invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice
        rule    TYPE string.

ENDCLASS.


CLASS ltcl_rule IMPLEMENTATION.

  METHOD valid.

    result = VALUE #(
      number           = `RE-2027-0001`
      issue_date       = `20270115`
      type_code        = `380`
      currency         = `EUR`
      due_date         = `20270214`
      buyer_reference  = `04011000-12345-34`
      business_process = `urn:fdc:peppol.eu:2017:poacc:billing:01:1.0`
      specification_id = `urn:cen.eu:en16931:2017#compliant#urn:xeinkauf.de:kosit:xrechnung_3.0`
      seller           = VALUE #(
        name               = `ACME GmbH`
        vat_id             = `DE123456789`
        electronic_address = VALUE #( id = `invoice@acme.example` scheme = `EM` )
        address            = VALUE #( line1 = `Example Street 1` city = `Berlin` post_code = `10115` country = `DE` )
        contact            = VALUE #( name = `Accounts receivable` phone = `+49 30 1234567`
                                      email = `ar@acme.example` ) )
      buyer            = VALUE #(
        name               = `Example AG`
        electronic_address = VALUE #( id = `invoices@example.example` scheme = `EM` )
        address            = VALUE #( line1 = `Sample Road 2` city = `Hamburg` post_code = `20095` country = `DE` ) )
      delivery         = VALUE #( date = `20270110` )
      payment          = VALUE #( means_code = `58`
                                  t_account  = VALUE #( ( id = `DE91100000000123456789` ) )
                                  terms      = `Payable within 30 days net` )
      totals           = VALUE #( line_total = `1200.00` net_total = `1200.00` vat_total = `228.00`
                                  gross_total = `1428.00` due = `1428.00` )
      t_vat            = VALUE #( ( taxable_amount = `1200.00` tax_amount = `228.00` category = `S` rate = 19 ) )
      t_line           = VALUE #( ( id = `1` name = `Pump` quantity = 12 unit = `C62` net_price = `100.00`
                                    net_amount = `1200.00` vat_category = `S` vat_rate = 19 ) ) ).

  ENDMETHOD.

  METHOD assert_breaks.

    DATA(lt_finding) = zabapdoc_cl_adoc_einv_rule=>check( invoice ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( line_exists( lt_finding[ rule = rule ] ) )
                                      msg = |{ rule } is not reported| ).

  ENDMETHOD.

  METHOD valid_breaks_none.

    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv_rule=>check( valid( ) ) ).

  ENDMETHOD.

  METHOD presence_document.

    DATA(ls_invoice) = valid( ).
    CLEAR ls_invoice-specification_id.
    assert_breaks( invoice = ls_invoice rule = `BR-01` ).

    ls_invoice = valid( ).
    CLEAR ls_invoice-number.
    assert_breaks( invoice = ls_invoice rule = `BR-02` ).

    ls_invoice = valid( ).
    CLEAR ls_invoice-issue_date.
    assert_breaks( invoice = ls_invoice rule = `BR-03` ).

    ls_invoice = valid( ).
    CLEAR ls_invoice-type_code.
    assert_breaks( invoice = ls_invoice rule = `BR-04` ).

    ls_invoice = valid( ).
    CLEAR ls_invoice-currency.
    assert_breaks( invoice = ls_invoice rule = `BR-05` ).

    ls_invoice = valid( ).
    CLEAR ls_invoice-t_line.
    assert_breaks( invoice = ls_invoice rule = `BR-16` ).

    ls_invoice = valid( ).
    ls_invoice-period_start = `20270131`.
    ls_invoice-period_end = `20270101`.
    assert_breaks( invoice = ls_invoice rule = `BR-29` ).

  ENDMETHOD.

  METHOD presence_parties.

    DATA(ls_invoice) = valid( ).
    CLEAR ls_invoice-seller-name.
    assert_breaks( invoice = ls_invoice rule = `BR-06` ).

    ls_invoice = valid( ).
    CLEAR ls_invoice-buyer-name.
    assert_breaks( invoice = ls_invoice rule = `BR-07` ).

    ls_invoice = valid( ).
    CLEAR ls_invoice-seller-address.
    assert_breaks( invoice = ls_invoice rule = `BR-08` ).

    ls_invoice = valid( ).
    CLEAR ls_invoice-seller-address-country.
    assert_breaks( invoice = ls_invoice rule = `BR-09` ).

    ls_invoice = valid( ).
    CLEAR ls_invoice-buyer-address.
    assert_breaks( invoice = ls_invoice rule = `BR-10` ).

    ls_invoice = valid( ).
    CLEAR ls_invoice-buyer-address-country.
    assert_breaks( invoice = ls_invoice rule = `BR-11` ).

    ls_invoice = valid( ).
    ls_invoice-payee-t_id = VALUE #( ( id = `P-1` ) ).
    assert_breaks( invoice = ls_invoice rule = `BR-17` ).

    ls_invoice = valid( ).
    ls_invoice-tax_representative-vat_id = `DE111111111`.
    assert_breaks( invoice = ls_invoice rule = `BR-18` ).
    assert_breaks( invoice = ls_invoice rule = `BR-19` ).

    ls_invoice = valid( ).
    ls_invoice-tax_representative = VALUE #( name = `Rep` address = VALUE #( city = `Munich` ) ).
    assert_breaks( invoice = ls_invoice rule = `BR-20` ).
    assert_breaks( invoice = ls_invoice rule = `BR-56` ).

    ls_invoice = valid( ).
    CLEAR ls_invoice-seller-electronic_address-scheme.
    assert_breaks( invoice = ls_invoice rule = `BR-62` ).

    ls_invoice = valid( ).
    CLEAR ls_invoice-buyer-electronic_address-scheme.
    assert_breaks( invoice = ls_invoice rule = `BR-63` ).

  ENDMETHOD.

  METHOD presence_lines.

    DATA(ls_invoice) = valid( ).
    CLEAR ls_invoice-t_line[ 1 ]-id.
    assert_breaks( invoice = ls_invoice rule = `BR-21` ).

    ls_invoice = valid( ).
    CLEAR ls_invoice-t_line[ 1 ]-unit.
    assert_breaks( invoice = ls_invoice rule = `BR-23` ).

    ls_invoice = valid( ).
    CLEAR ls_invoice-t_line[ 1 ]-name.
    assert_breaks( invoice = ls_invoice rule = `BR-25` ).

    ls_invoice = valid( ).
    ls_invoice-t_line[ 1 ]-net_price = -1.
    assert_breaks( invoice = ls_invoice rule = `BR-27` ).

    ls_invoice = valid( ).
    ls_invoice-t_line[ 1 ]-gross_price = -1.
    assert_breaks( invoice = ls_invoice rule = `BR-28` ).

    ls_invoice = valid( ).
    ls_invoice-t_line[ 1 ]-period_start = `20270131`.
    ls_invoice-t_line[ 1 ]-period_end = `20270101`.
    assert_breaks( invoice = ls_invoice rule = `BR-30` ).

    ls_invoice = valid( ).
    ls_invoice-t_line[ 1 ]-t_attribute = VALUE #( ( name = `Colour` ) ).
    assert_breaks( invoice = ls_invoice rule = `BR-54` ).

    ls_invoice = valid( ).
    ls_invoice-t_line[ 1 ]-standard_id-id = `4012345000009`.
    assert_breaks( invoice = ls_invoice rule = `BR-64` ).

    ls_invoice = valid( ).
    ls_invoice-t_line[ 1 ]-t_classification = VALUE #( ( id = `42121500` ) ).
    assert_breaks( invoice = ls_invoice rule = `BR-65` ).

  ENDMETHOD.

  METHOD presence_charges.

    DATA(ls_invoice) = valid( ).
    ls_invoice-t_allowance_charge = VALUE #( ( charge = abap_false amount = 1 ) ).
    assert_breaks( invoice = ls_invoice rule = `BR-32` ).
    assert_breaks( invoice = ls_invoice rule = `BR-33` ).

    ls_invoice-t_allowance_charge = VALUE #( ( charge = abap_true amount = 1 ) ).
    assert_breaks( invoice = ls_invoice rule = `BR-37` ).
    assert_breaks( invoice = ls_invoice rule = `BR-38` ).

    ls_invoice = valid( ).
    ls_invoice-t_line[ 1 ]-t_allowance_charge = VALUE #( ( charge = abap_false amount = 1 ) ).
    assert_breaks( invoice = ls_invoice rule = `BR-42` ).

    ls_invoice-t_line[ 1 ]-t_allowance_charge = VALUE #( ( charge = abap_true amount = 1 ) ).
    assert_breaks( invoice = ls_invoice rule = `BR-44` ).

    ls_invoice = valid( ).
    CLEAR ls_invoice-t_vat[ 1 ]-category.
    assert_breaks( invoice = ls_invoice rule = `BR-47` ).

  ENDMETHOD.

  METHOD presence_payment.

    DATA(ls_invoice) = valid( ).
    CLEAR ls_invoice-payment-means_code.
    assert_breaks( invoice = ls_invoice rule = `BR-49` ).

    ls_invoice = valid( ).
    ls_invoice-payment-t_account = VALUE #( ( name = `ACME GmbH` ) ).
    assert_breaks( invoice = ls_invoice rule = `BR-50` ).
    assert_breaks( invoice = ls_invoice rule = `BR-61` ).

    ls_invoice = valid( ).
    ls_invoice-payment-card-holder = `Example Person`.
    assert_breaks( invoice = ls_invoice rule = `BR-51` ).

  ENDMETHOD.

  METHOD presence_other.

    DATA(ls_invoice) = valid( ).
    ls_invoice-t_attachment = VALUE #( ( description = `Timesheet` ) ).
    assert_breaks( invoice = ls_invoice rule = `BR-52` ).

    ls_invoice = valid( ).
    ls_invoice-tax_currency = `USD`.
    assert_breaks( invoice = ls_invoice rule = `BR-53` ).

    ls_invoice = valid( ).
    ls_invoice-t_preceding = VALUE #( ( issue_date = `20261201` ) ).
    assert_breaks( invoice = ls_invoice rule = `BR-55` ).

    ls_invoice = valid( ).
    ls_invoice-delivery-address-city = `Hamburg`.
    assert_breaks( invoice = ls_invoice rule = `BR-57` ).

  ENDMETHOD.

  METHOD conditions.

    DATA(ls_invoice) = valid( ).
    ls_invoice-tax_point_date = `20270115`.
    ls_invoice-tax_point_code = `5`.
    assert_breaks( invoice = ls_invoice rule = `BR-CO-03` ).

    ls_invoice = valid( ).
    CLEAR ls_invoice-t_line[ 1 ]-vat_category.
    assert_breaks( invoice = ls_invoice rule = `BR-CO-04` ).

    ls_invoice = valid( ).
    ls_invoice-seller-vat_id = `123456789`.
    assert_breaks( invoice = ls_invoice rule = `BR-CO-09` ).
    ls_invoice = valid( ).
    ls_invoice-buyer-vat_id = `XX123`.
    assert_breaks( invoice = ls_invoice rule = `BR-CO-09` ).
    " Greece is EL, not GR
    ls_invoice-buyer-vat_id = `EL123456789`.
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv_rule=>check( ls_invoice ) ).

    ls_invoice = valid( ).
    CLEAR ls_invoice-t_vat.
    assert_breaks( invoice = ls_invoice rule = `BR-CO-18` ).

    ls_invoice = valid( ).
    ls_invoice-t_allowance_charge = VALUE #( ( charge = abap_false amount = 1 vat_category = `S` vat_rate = 19 ) ).
    assert_breaks( invoice = ls_invoice rule = `BR-CO-21` ).
    ls_invoice-t_allowance_charge = VALUE #( ( charge = abap_true amount = 1 vat_category = `S` vat_rate = 19 ) ).
    assert_breaks( invoice = ls_invoice rule = `BR-CO-22` ).

    ls_invoice = valid( ).
    ls_invoice-t_line[ 1 ]-t_allowance_charge = VALUE #( ( charge = abap_false amount = 1 ) ).
    assert_breaks( invoice = ls_invoice rule = `BR-CO-23` ).
    ls_invoice-t_line[ 1 ]-t_allowance_charge = VALUE #( ( charge = abap_true amount = 1 ) ).
    assert_breaks( invoice = ls_invoice rule = `BR-CO-24` ).

    ls_invoice = valid( ).
    CLEAR: ls_invoice-due_date, ls_invoice-payment-terms.
    assert_breaks( invoice = ls_invoice rule = `BR-CO-25` ).

    ls_invoice = valid( ).
    CLEAR ls_invoice-seller-vat_id.
    assert_breaks( invoice = ls_invoice rule = `BR-CO-26` ).

  ENDMETHOD.

  METHOD calculations.

    DATA(ls_invoice) = valid( ).
    ls_invoice-t_line[ 1 ]-net_amount = `1199.99`.
    assert_breaks( invoice = ls_invoice rule = `BR-CO-10` ).

    ls_invoice = valid( ).
    ls_invoice-totals-allowance_total = 1.
    assert_breaks( invoice = ls_invoice rule = `BR-CO-11` ).

    ls_invoice = valid( ).
    ls_invoice-totals-charge_total = 1.
    assert_breaks( invoice = ls_invoice rule = `BR-CO-12` ).

    ls_invoice = valid( ).
    ls_invoice-totals-net_total = `1199.00`.
    assert_breaks( invoice = ls_invoice rule = `BR-CO-13` ).

    ls_invoice = valid( ).
    ls_invoice-totals-vat_total = `228.01`.
    assert_breaks( invoice = ls_invoice rule = `BR-CO-14` ).

    ls_invoice = valid( ).
    ls_invoice-totals-gross_total = `1428.01`.
    assert_breaks( invoice = ls_invoice rule = `BR-CO-15` ).

    ls_invoice = valid( ).
    ls_invoice-totals-due = `1000.00`.
    assert_breaks( invoice = ls_invoice rule = `BR-CO-16` ).

    ls_invoice = valid( ).
    ls_invoice-t_vat[ 1 ]-tax_amount = `228.01`.
    assert_breaks( invoice = ls_invoice rule = `BR-CO-17` ).

    " what calculate( ) fills breaks none of them
    ls_invoice = valid( ).
    ls_invoice-t_line[ 1 ]-net_price = `0.125`.
    ls_invoice-t_allowance_charge = VALUE #( ( charge = abap_false base_amount = `1.50` percent = 10
                                               vat_category = `S` vat_rate = 19 reason = `Discount` ) ).
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv_rule=>check(
                                             zabapdoc_cl_adoc_einv=>calculate( ls_invoice ) ) ).

  ENDMETHOD.

  METHOD code_lists.

    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.

    ls_invoice = valid( ).
    ls_invoice-type_code = `999`.
    assert_breaks( invoice = ls_invoice rule = `BR-CL-01` ).

    ls_invoice = valid( ).
    ls_invoice-currency = `EURO`.
    assert_breaks( invoice = ls_invoice rule = `BR-CL-04` ).

    ls_invoice = valid( ).
    ls_invoice-tax_currency = `ABC`.
    assert_breaks( invoice = ls_invoice rule = `BR-CL-05` ).

    ls_invoice = valid( ).
    ls_invoice-tax_point_code = `3`.
    assert_breaks( invoice = ls_invoice rule = `BR-CL-06` ).

    ls_invoice = valid( ).
    ls_invoice-object_id = VALUE #( id = `OBJ-9` scheme = `Q9Z` ).
    assert_breaks( invoice = ls_invoice rule = `BR-CL-07` ).

    ls_invoice = valid( ).
    ls_invoice-t_note = VALUE #( ( subject_code = `XYZ1` text = `Note` ) ).
    assert_breaks( invoice = ls_invoice rule = `BR-CL-08` ).

    ls_invoice = valid( ).
    ls_invoice-seller-t_id = VALUE #( ( id = `4000001123452` scheme = `9999` ) ).
    assert_breaks( invoice = ls_invoice rule = `BR-CL-10` ).

    ls_invoice = valid( ).
    ls_invoice-seller-legal_id = VALUE #( id = `HRB 12345` scheme = `HRB` ).
    assert_breaks( invoice = ls_invoice rule = `BR-CL-11` ).

    ls_invoice = valid( ).
    ls_invoice-t_line[ 1 ]-t_classification = VALUE #( ( id = `42121500` scheme = `QQ` ) ).
    assert_breaks( invoice = ls_invoice rule = `BR-CL-13` ).

    ls_invoice = valid( ).
    ls_invoice-buyer-address-country = `XY`.
    assert_breaks( invoice = ls_invoice rule = `BR-CL-14` ).

    ls_invoice = valid( ).
    ls_invoice-t_line[ 1 ]-origin_country = `XY`.
    assert_breaks( invoice = ls_invoice rule = `BR-CL-15` ).

    ls_invoice = valid( ).
    ls_invoice-payment-means_code = `999`.
    assert_breaks( invoice = ls_invoice rule = `BR-CL-16` ).

    ls_invoice = valid( ).
    ls_invoice-t_allowance_charge = VALUE #( ( charge = abap_true amount = 0 vat_category = `X` reason = `Freight` ) ).
    assert_breaks( invoice = ls_invoice rule = `BR-CL-17` ).

    ls_invoice = valid( ).
    ls_invoice-t_line[ 1 ]-vat_category = `X`.
    assert_breaks( invoice = ls_invoice rule = `BR-CL-18` ).

    ls_invoice = valid( ).
    ls_invoice-t_allowance_charge = VALUE #( ( charge = abap_false amount = 0 vat_category = `S` vat_rate = 19 reason_code = `FC` ) ).
    assert_breaks( invoice = ls_invoice rule = `BR-CL-19` ).

    ls_invoice = valid( ).
    ls_invoice-t_allowance_charge = VALUE #( ( charge = abap_true amount = 0 vat_category = `S` vat_rate = 19 reason_code = `95` ) ).
    assert_breaks( invoice = ls_invoice rule = `BR-CL-20` ).

    ls_invoice = valid( ).
    ls_invoice-t_line[ 1 ]-standard_id = VALUE #( id = `4012345000009` scheme = `GTIN` ).
    assert_breaks( invoice = ls_invoice rule = `BR-CL-21` ).

    ls_invoice = valid( ).
    ls_invoice-t_vat[ 1 ]-exemption_code = `VATEX-XX`.
    assert_breaks( invoice = ls_invoice rule = `BR-CL-22` ).

    ls_invoice = valid( ).
    ls_invoice-t_line[ 1 ]-unit = `PIECE`.
    assert_breaks( invoice = ls_invoice rule = `BR-CL-23` ).

    ls_invoice = valid( ).
    ls_invoice-t_attachment = VALUE #( ( id = `TS-1` mime_code = `application/zip` ) ).
    assert_breaks( invoice = ls_invoice rule = `BR-CL-24` ).

    ls_invoice = valid( ).
    ls_invoice-seller-electronic_address-scheme = `MAIL`.
    assert_breaks( invoice = ls_invoice rule = `BR-CL-25` ).

    ls_invoice = valid( ).
    ls_invoice-delivery-location_id = VALUE #( id = `4000001987658` scheme = `GLN` ).
    assert_breaks( invoice = ls_invoice rule = `BR-CL-26` ).

    " a code of the list breaks none
    ls_invoice = valid( ).
    ls_invoice-t_line[ 1 ]-unit = `H87`.
    ls_invoice-seller-t_id = VALUE #( ( id = `4000001123452` scheme = `0088` ) ).
    ls_invoice-t_note = VALUE #( ( subject_code = `AAI` text = `Note` ) ).
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv_rule=>check( ls_invoice ) ).

  ENDMETHOD.

  METHOD of_category.

    result = valid( ).
    result-t_line[ 1 ]-vat_category = category.
    result-t_line[ 1 ]-vat_rate = rate.
    result = zabapdoc_cl_adoc_einv=>calculate( result ).
    IF category = `E` OR category = `AE` OR category = `K` OR category = `G` OR category = `O`.
      result-t_vat[ 1 ]-exemption_reason = `Exempt`.
    ENDIF.
    IF category = `AE` OR category = `K`.
      result-buyer-vat_id = `FR12345678901`.
    ENDIF.
    IF category = `K`.
      result-delivery-address-country = `FR`.
    ENDIF.
    IF category = `O`.
      CLEAR result-seller-vat_id.
      result-seller-legal_id-id = `HRB 12345`.
    ENDIF.

  ENDMETHOD.

  METHOD vat_s.

    DATA(ls_valid) = of_category( category = `S` rate = 19 ).
    cl_abap_unit_assert=>assert_initial( act = zabapdoc_cl_adoc_einv_rule=>check( ls_valid )
                                         msg = `S` ).
    DATA(ls_invoice) = ls_valid.

    CLEAR ls_invoice-t_vat.
    assert_breaks( invoice = ls_invoice rule = `BR-S-01` ).

    ls_invoice = ls_valid.
    CLEAR: ls_invoice-seller-vat_id, ls_invoice-seller-tax_id.
    assert_breaks( invoice = ls_invoice rule = `BR-S-02` ).
    ls_invoice-t_allowance_charge = VALUE #( ( charge = abap_false vat_category = `S` vat_rate = 19 reason = `Discount` )
                                             ( charge = abap_true vat_category = `S` vat_rate = 19 reason = `Freight` ) ).
    assert_breaks( invoice = ls_invoice rule = `BR-S-03` ).
    assert_breaks( invoice = ls_invoice rule = `BR-S-04` ).

    ls_invoice = ls_valid.
    ls_invoice-t_line[ 1 ]-vat_rate = 0.
    ls_invoice-t_allowance_charge = VALUE #( ( charge = abap_false vat_category = `S` vat_rate = 0 reason = `Discount` )
                                             ( charge = abap_true vat_category = `S` vat_rate = 0 reason = `Freight` ) ).
    assert_breaks( invoice = ls_invoice rule = `BR-S-05` ).
    assert_breaks( invoice = ls_invoice rule = `BR-S-06` ).
    assert_breaks( invoice = ls_invoice rule = `BR-S-07` ).

    ls_invoice = ls_valid.
    ls_invoice-t_vat[ 1 ]-taxable_amount = ls_invoice-t_vat[ 1 ]-taxable_amount + 1.
    assert_breaks( invoice = ls_invoice rule = `BR-S-08` ).

    ls_invoice = ls_valid.
    ls_invoice-t_vat[ 1 ]-tax_amount = ls_invoice-t_vat[ 1 ]-tax_amount + 1.
    assert_breaks( invoice = ls_invoice rule = `BR-S-09` ).

    ls_invoice = ls_valid.
    ls_invoice-t_vat[ 1 ]-exemption_reason = `Exempt`.
    assert_breaks( invoice = ls_invoice rule = `BR-S-10` ).

  ENDMETHOD.

  METHOD vat_z.

    DATA(ls_valid) = of_category( category = `Z` rate = 0 ).
    cl_abap_unit_assert=>assert_initial( act = zabapdoc_cl_adoc_einv_rule=>check( ls_valid )
                                         msg = `Z` ).
    DATA(ls_invoice) = ls_valid.

    CLEAR ls_invoice-t_vat.
    assert_breaks( invoice = ls_invoice rule = `BR-Z-01` ).

    ls_invoice = ls_valid.
    CLEAR: ls_invoice-seller-vat_id, ls_invoice-seller-tax_id.
    assert_breaks( invoice = ls_invoice rule = `BR-Z-02` ).
    ls_invoice-t_allowance_charge = VALUE #( ( charge = abap_false vat_category = `Z` vat_rate = 0 reason = `Discount` )
                                             ( charge = abap_true vat_category = `Z` vat_rate = 0 reason = `Freight` ) ).
    assert_breaks( invoice = ls_invoice rule = `BR-Z-03` ).
    assert_breaks( invoice = ls_invoice rule = `BR-Z-04` ).

    ls_invoice = ls_valid.
    ls_invoice-t_line[ 1 ]-vat_rate = 5.
    ls_invoice-t_allowance_charge = VALUE #( ( charge = abap_false vat_category = `Z` vat_rate = 5 reason = `Discount` )
                                             ( charge = abap_true vat_category = `Z` vat_rate = 5 reason = `Freight` ) ).
    assert_breaks( invoice = ls_invoice rule = `BR-Z-05` ).
    assert_breaks( invoice = ls_invoice rule = `BR-Z-06` ).
    assert_breaks( invoice = ls_invoice rule = `BR-Z-07` ).

    ls_invoice = ls_valid.
    ls_invoice-t_vat[ 1 ]-taxable_amount = ls_invoice-t_vat[ 1 ]-taxable_amount + 1.
    assert_breaks( invoice = ls_invoice rule = `BR-Z-08` ).

    ls_invoice = ls_valid.
    ls_invoice-t_vat[ 1 ]-tax_amount = ls_invoice-t_vat[ 1 ]-tax_amount + 1.
    assert_breaks( invoice = ls_invoice rule = `BR-Z-09` ).

    ls_invoice = ls_valid.
    ls_invoice-t_vat[ 1 ]-exemption_reason = `Exempt`.
    assert_breaks( invoice = ls_invoice rule = `BR-Z-10` ).

  ENDMETHOD.

  METHOD vat_e.

    DATA(ls_valid) = of_category( category = `E` rate = 0 ).
    cl_abap_unit_assert=>assert_initial( act = zabapdoc_cl_adoc_einv_rule=>check( ls_valid )
                                         msg = `E` ).
    DATA(ls_invoice) = ls_valid.

    CLEAR ls_invoice-t_vat.
    assert_breaks( invoice = ls_invoice rule = `BR-E-01` ).

    ls_invoice = ls_valid.
    CLEAR: ls_invoice-seller-vat_id, ls_invoice-seller-tax_id.
    assert_breaks( invoice = ls_invoice rule = `BR-E-02` ).
    ls_invoice-t_allowance_charge = VALUE #( ( charge = abap_false vat_category = `E` vat_rate = 0 reason = `Discount` )
                                             ( charge = abap_true vat_category = `E` vat_rate = 0 reason = `Freight` ) ).
    assert_breaks( invoice = ls_invoice rule = `BR-E-03` ).
    assert_breaks( invoice = ls_invoice rule = `BR-E-04` ).

    ls_invoice = ls_valid.
    ls_invoice-t_line[ 1 ]-vat_rate = 5.
    ls_invoice-t_allowance_charge = VALUE #( ( charge = abap_false vat_category = `E` vat_rate = 5 reason = `Discount` )
                                             ( charge = abap_true vat_category = `E` vat_rate = 5 reason = `Freight` ) ).
    assert_breaks( invoice = ls_invoice rule = `BR-E-05` ).
    assert_breaks( invoice = ls_invoice rule = `BR-E-06` ).
    assert_breaks( invoice = ls_invoice rule = `BR-E-07` ).

    ls_invoice = ls_valid.
    ls_invoice-t_vat[ 1 ]-taxable_amount = ls_invoice-t_vat[ 1 ]-taxable_amount + 1.
    assert_breaks( invoice = ls_invoice rule = `BR-E-08` ).

    ls_invoice = ls_valid.
    ls_invoice-t_vat[ 1 ]-tax_amount = ls_invoice-t_vat[ 1 ]-tax_amount + 1.
    assert_breaks( invoice = ls_invoice rule = `BR-E-09` ).

    ls_invoice = ls_valid.
    CLEAR: ls_invoice-t_vat[ 1 ]-exemption_reason, ls_invoice-t_vat[ 1 ]-exemption_code.
    assert_breaks( invoice = ls_invoice rule = `BR-E-10` ).

  ENDMETHOD.

  METHOD vat_ae.

    DATA(ls_valid) = of_category( category = `AE` rate = 0 ).
    cl_abap_unit_assert=>assert_initial( act = zabapdoc_cl_adoc_einv_rule=>check( ls_valid )
                                         msg = `AE` ).
    DATA(ls_invoice) = ls_valid.

    CLEAR ls_invoice-t_vat.
    assert_breaks( invoice = ls_invoice rule = `BR-AE-01` ).

    ls_invoice = ls_valid.
    CLEAR: ls_invoice-buyer-vat_id, ls_invoice-buyer-legal_id.
    assert_breaks( invoice = ls_invoice rule = `BR-AE-02` ).
    ls_invoice-t_allowance_charge = VALUE #( ( charge = abap_false vat_category = `AE` vat_rate = 0 reason = `Discount` )
                                             ( charge = abap_true vat_category = `AE` vat_rate = 0 reason = `Freight` ) ).
    assert_breaks( invoice = ls_invoice rule = `BR-AE-03` ).
    assert_breaks( invoice = ls_invoice rule = `BR-AE-04` ).

    ls_invoice = ls_valid.
    ls_invoice-t_line[ 1 ]-vat_rate = 5.
    ls_invoice-t_allowance_charge = VALUE #( ( charge = abap_false vat_category = `AE` vat_rate = 5 reason = `Discount` )
                                             ( charge = abap_true vat_category = `AE` vat_rate = 5 reason = `Freight` ) ).
    assert_breaks( invoice = ls_invoice rule = `BR-AE-05` ).
    assert_breaks( invoice = ls_invoice rule = `BR-AE-06` ).
    assert_breaks( invoice = ls_invoice rule = `BR-AE-07` ).

    ls_invoice = ls_valid.
    ls_invoice-t_vat[ 1 ]-taxable_amount = ls_invoice-t_vat[ 1 ]-taxable_amount + 1.
    assert_breaks( invoice = ls_invoice rule = `BR-AE-08` ).

    ls_invoice = ls_valid.
    ls_invoice-t_vat[ 1 ]-tax_amount = ls_invoice-t_vat[ 1 ]-tax_amount + 1.
    assert_breaks( invoice = ls_invoice rule = `BR-AE-09` ).

    ls_invoice = ls_valid.
    CLEAR: ls_invoice-t_vat[ 1 ]-exemption_reason, ls_invoice-t_vat[ 1 ]-exemption_code.
    assert_breaks( invoice = ls_invoice rule = `BR-AE-10` ).

  ENDMETHOD.

  METHOD vat_ic.

    DATA(ls_valid) = of_category( category = `K` rate = 0 ).
    cl_abap_unit_assert=>assert_initial( act = zabapdoc_cl_adoc_einv_rule=>check( ls_valid )
                                         msg = `K` ).
    DATA(ls_invoice) = ls_valid.

    CLEAR ls_invoice-t_vat.
    assert_breaks( invoice = ls_invoice rule = `BR-IC-01` ).

    ls_invoice = ls_valid.
    CLEAR: ls_invoice-buyer-vat_id, ls_invoice-buyer-legal_id.
    assert_breaks( invoice = ls_invoice rule = `BR-IC-02` ).
    ls_invoice-t_allowance_charge = VALUE #( ( charge = abap_false vat_category = `K` vat_rate = 0 reason = `Discount` )
                                             ( charge = abap_true vat_category = `K` vat_rate = 0 reason = `Freight` ) ).
    assert_breaks( invoice = ls_invoice rule = `BR-IC-03` ).
    assert_breaks( invoice = ls_invoice rule = `BR-IC-04` ).

    ls_invoice = ls_valid.
    ls_invoice-t_line[ 1 ]-vat_rate = 5.
    ls_invoice-t_allowance_charge = VALUE #( ( charge = abap_false vat_category = `K` vat_rate = 5 reason = `Discount` )
                                             ( charge = abap_true vat_category = `K` vat_rate = 5 reason = `Freight` ) ).
    assert_breaks( invoice = ls_invoice rule = `BR-IC-05` ).
    assert_breaks( invoice = ls_invoice rule = `BR-IC-06` ).
    assert_breaks( invoice = ls_invoice rule = `BR-IC-07` ).

    ls_invoice = ls_valid.
    ls_invoice-t_vat[ 1 ]-taxable_amount = ls_invoice-t_vat[ 1 ]-taxable_amount + 1.
    assert_breaks( invoice = ls_invoice rule = `BR-IC-08` ).

    ls_invoice = ls_valid.
    ls_invoice-t_vat[ 1 ]-tax_amount = ls_invoice-t_vat[ 1 ]-tax_amount + 1.
    assert_breaks( invoice = ls_invoice rule = `BR-IC-09` ).

    ls_invoice = ls_valid.
    CLEAR: ls_invoice-t_vat[ 1 ]-exemption_reason, ls_invoice-t_vat[ 1 ]-exemption_code.
    assert_breaks( invoice = ls_invoice rule = `BR-IC-10` ).

    ls_invoice = ls_valid.
    CLEAR: ls_invoice-delivery-date, ls_invoice-period_start, ls_invoice-period_end.
    assert_breaks( invoice = ls_invoice rule = `BR-IC-11` ).

    ls_invoice = ls_valid.
    CLEAR ls_invoice-delivery-address-country.
    assert_breaks( invoice = ls_invoice rule = `BR-IC-12` ).

  ENDMETHOD.

  METHOD vat_g.

    DATA(ls_valid) = of_category( category = `G` rate = 0 ).
    cl_abap_unit_assert=>assert_initial( act = zabapdoc_cl_adoc_einv_rule=>check( ls_valid )
                                         msg = `G` ).
    DATA(ls_invoice) = ls_valid.

    CLEAR ls_invoice-t_vat.
    assert_breaks( invoice = ls_invoice rule = `BR-G-01` ).

    ls_invoice = ls_valid.
    CLEAR: ls_invoice-seller-vat_id, ls_invoice-seller-tax_id.
    assert_breaks( invoice = ls_invoice rule = `BR-G-02` ).
    ls_invoice-t_allowance_charge = VALUE #( ( charge = abap_false vat_category = `G` vat_rate = 0 reason = `Discount` )
                                             ( charge = abap_true vat_category = `G` vat_rate = 0 reason = `Freight` ) ).
    assert_breaks( invoice = ls_invoice rule = `BR-G-03` ).
    assert_breaks( invoice = ls_invoice rule = `BR-G-04` ).

    ls_invoice = ls_valid.
    ls_invoice-t_line[ 1 ]-vat_rate = 5.
    ls_invoice-t_allowance_charge = VALUE #( ( charge = abap_false vat_category = `G` vat_rate = 5 reason = `Discount` )
                                             ( charge = abap_true vat_category = `G` vat_rate = 5 reason = `Freight` ) ).
    assert_breaks( invoice = ls_invoice rule = `BR-G-05` ).
    assert_breaks( invoice = ls_invoice rule = `BR-G-06` ).
    assert_breaks( invoice = ls_invoice rule = `BR-G-07` ).

    ls_invoice = ls_valid.
    ls_invoice-t_vat[ 1 ]-taxable_amount = ls_invoice-t_vat[ 1 ]-taxable_amount + 1.
    assert_breaks( invoice = ls_invoice rule = `BR-G-08` ).

    ls_invoice = ls_valid.
    ls_invoice-t_vat[ 1 ]-tax_amount = ls_invoice-t_vat[ 1 ]-tax_amount + 1.
    assert_breaks( invoice = ls_invoice rule = `BR-G-09` ).

    ls_invoice = ls_valid.
    CLEAR: ls_invoice-t_vat[ 1 ]-exemption_reason, ls_invoice-t_vat[ 1 ]-exemption_code.
    assert_breaks( invoice = ls_invoice rule = `BR-G-10` ).

  ENDMETHOD.

  METHOD vat_o.

    DATA(ls_valid) = of_category( category = `O` rate = 0 ).
    cl_abap_unit_assert=>assert_initial( act = zabapdoc_cl_adoc_einv_rule=>check( ls_valid )
                                         msg = `O` ).
    DATA(ls_invoice) = ls_valid.

    CLEAR ls_invoice-t_vat.
    assert_breaks( invoice = ls_invoice rule = `BR-O-01` ).

    ls_invoice = ls_valid.
    ls_invoice-seller-vat_id = `DE123456789`.
    assert_breaks( invoice = ls_invoice rule = `BR-O-02` ).
    ls_invoice-t_allowance_charge = VALUE #( ( charge = abap_false vat_category = `O` vat_rate = 0 reason = `Discount` )
                                             ( charge = abap_true vat_category = `O` vat_rate = 0 reason = `Freight` ) ).
    assert_breaks( invoice = ls_invoice rule = `BR-O-03` ).
    assert_breaks( invoice = ls_invoice rule = `BR-O-04` ).

    ls_invoice = ls_valid.
    ls_invoice-t_line[ 1 ]-vat_rate = 5.
    ls_invoice-t_allowance_charge = VALUE #( ( charge = abap_false vat_category = `O` vat_rate = 5 reason = `Discount` )
                                             ( charge = abap_true vat_category = `O` vat_rate = 5 reason = `Freight` ) ).
    assert_breaks( invoice = ls_invoice rule = `BR-O-05` ).
    assert_breaks( invoice = ls_invoice rule = `BR-O-06` ).
    assert_breaks( invoice = ls_invoice rule = `BR-O-07` ).

    ls_invoice = ls_valid.
    ls_invoice-t_vat[ 1 ]-taxable_amount = ls_invoice-t_vat[ 1 ]-taxable_amount + 1.
    assert_breaks( invoice = ls_invoice rule = `BR-O-08` ).

    ls_invoice = ls_valid.
    ls_invoice-t_vat[ 1 ]-tax_amount = ls_invoice-t_vat[ 1 ]-tax_amount + 1.
    assert_breaks( invoice = ls_invoice rule = `BR-O-09` ).

    ls_invoice = ls_valid.
    CLEAR: ls_invoice-t_vat[ 1 ]-exemption_reason, ls_invoice-t_vat[ 1 ]-exemption_code.
    assert_breaks( invoice = ls_invoice rule = `BR-O-10` ).

    ls_invoice = ls_valid.
    INSERT VALUE #( category = `S` rate = 19 ) INTO TABLE ls_invoice-t_vat.
    assert_breaks( invoice = ls_invoice rule = `BR-O-11` ).

    ls_invoice = ls_valid.
    INSERT VALUE #( id = `2` name = `Pump` quantity = 1 unit = `C62` vat_category = `S` vat_rate = 19 )
           INTO TABLE ls_invoice-t_line.
    assert_breaks( invoice = ls_invoice rule = `BR-O-12` ).

    ls_invoice = ls_valid.
    ls_invoice-t_allowance_charge = VALUE #( ( charge = abap_false vat_category = `S` vat_rate = 19 reason = `Discount` )
                                             ( charge = abap_true vat_category = `S` vat_rate = 19 reason = `Freight` ) ).
    assert_breaks( invoice = ls_invoice rule = `BR-O-13` ).
    assert_breaks( invoice = ls_invoice rule = `BR-O-14` ).

  ENDMETHOD.

  METHOD vat_af.

    DATA(ls_valid) = of_category( category = `L` rate = 7 ).
    cl_abap_unit_assert=>assert_initial( act = zabapdoc_cl_adoc_einv_rule=>check( ls_valid )
                                         msg = `L` ).
    DATA(ls_invoice) = ls_valid.

    CLEAR ls_invoice-t_vat.
    assert_breaks( invoice = ls_invoice rule = `BR-AF-01` ).

    ls_invoice = ls_valid.
    CLEAR: ls_invoice-seller-vat_id, ls_invoice-seller-tax_id.
    assert_breaks( invoice = ls_invoice rule = `BR-AF-02` ).
    ls_invoice-t_allowance_charge = VALUE #( ( charge = abap_false vat_category = `L` vat_rate = 7 reason = `Discount` )
                                             ( charge = abap_true vat_category = `L` vat_rate = 7 reason = `Freight` ) ).
    assert_breaks( invoice = ls_invoice rule = `BR-AF-03` ).
    assert_breaks( invoice = ls_invoice rule = `BR-AF-04` ).

    ls_invoice = ls_valid.
    ls_invoice-t_line[ 1 ]-vat_rate = -1.
    ls_invoice-t_allowance_charge = VALUE #( ( charge = abap_false vat_category = `L` vat_rate = -1 reason = `Discount` )
                                             ( charge = abap_true vat_category = `L` vat_rate = -1 reason = `Freight` ) ).
    assert_breaks( invoice = ls_invoice rule = `BR-AF-05` ).
    assert_breaks( invoice = ls_invoice rule = `BR-AF-06` ).
    assert_breaks( invoice = ls_invoice rule = `BR-AF-07` ).

    ls_invoice = ls_valid.
    ls_invoice-t_vat[ 1 ]-taxable_amount = ls_invoice-t_vat[ 1 ]-taxable_amount + 1.
    assert_breaks( invoice = ls_invoice rule = `BR-AF-08` ).

    ls_invoice = ls_valid.
    ls_invoice-t_vat[ 1 ]-tax_amount = ls_invoice-t_vat[ 1 ]-tax_amount + 1.
    assert_breaks( invoice = ls_invoice rule = `BR-AF-09` ).

    ls_invoice = ls_valid.
    ls_invoice-t_vat[ 1 ]-exemption_reason = `Exempt`.
    assert_breaks( invoice = ls_invoice rule = `BR-AF-10` ).

  ENDMETHOD.

  METHOD vat_ag.

    DATA(ls_valid) = of_category( category = `M` rate = 7 ).
    cl_abap_unit_assert=>assert_initial( act = zabapdoc_cl_adoc_einv_rule=>check( ls_valid )
                                         msg = `M` ).
    DATA(ls_invoice) = ls_valid.

    CLEAR ls_invoice-t_vat.
    assert_breaks( invoice = ls_invoice rule = `BR-AG-01` ).

    ls_invoice = ls_valid.
    CLEAR: ls_invoice-seller-vat_id, ls_invoice-seller-tax_id.
    assert_breaks( invoice = ls_invoice rule = `BR-AG-02` ).
    ls_invoice-t_allowance_charge = VALUE #( ( charge = abap_false vat_category = `M` vat_rate = 7 reason = `Discount` )
                                             ( charge = abap_true vat_category = `M` vat_rate = 7 reason = `Freight` ) ).
    assert_breaks( invoice = ls_invoice rule = `BR-AG-03` ).
    assert_breaks( invoice = ls_invoice rule = `BR-AG-04` ).

    ls_invoice = ls_valid.
    ls_invoice-t_line[ 1 ]-vat_rate = -1.
    ls_invoice-t_allowance_charge = VALUE #( ( charge = abap_false vat_category = `M` vat_rate = -1 reason = `Discount` )
                                             ( charge = abap_true vat_category = `M` vat_rate = -1 reason = `Freight` ) ).
    assert_breaks( invoice = ls_invoice rule = `BR-AG-05` ).
    assert_breaks( invoice = ls_invoice rule = `BR-AG-06` ).
    assert_breaks( invoice = ls_invoice rule = `BR-AG-07` ).

    ls_invoice = ls_valid.
    ls_invoice-t_vat[ 1 ]-taxable_amount = ls_invoice-t_vat[ 1 ]-taxable_amount + 1.
    assert_breaks( invoice = ls_invoice rule = `BR-AG-08` ).

    ls_invoice = ls_valid.
    ls_invoice-t_vat[ 1 ]-tax_amount = ls_invoice-t_vat[ 1 ]-tax_amount + 1.
    assert_breaks( invoice = ls_invoice rule = `BR-AG-09` ).

    ls_invoice = ls_valid.
    ls_invoice-t_vat[ 1 ]-exemption_reason = `Exempt`.
    assert_breaks( invoice = ls_invoice rule = `BR-AG-10` ).

  ENDMETHOD.

  METHOD vat_b.

    DATA(ls_valid) = of_category( category = `B` rate = 22 ).
    ls_valid-seller-address-country = `IT`.
    ls_valid-buyer-address-country = `IT`.
    ls_valid-seller-vat_id = `IT12345678901`.
    cl_abap_unit_assert=>assert_initial( act = zabapdoc_cl_adoc_einv_rule=>check( ls_valid )
                                         msg = `B` ).

    DATA(ls_invoice) = ls_valid.
    ls_invoice-buyer-address-country = `DE`.
    assert_breaks( invoice = ls_invoice rule = `BR-B-01` ).

    ls_invoice = ls_valid.
    INSERT VALUE #( id = `2` name = `Pump` quantity = 1 unit = `C62` vat_category = `S` vat_rate = 22 )
           INTO TABLE ls_invoice-t_line.
    assert_breaks( invoice = ls_invoice rule = `BR-B-02` ).

  ENDMETHOD.

  METHOD graded.

    " a tax amount less than one unit off: a warning, one unit or more: an error
    DATA(ls_invoice) = valid( ).
    ls_invoice-t_vat[ 1 ]-tax_amount = `228.01`.
    ls_invoice-totals-vat_total = `228.01`.
    ls_invoice-totals-gross_total = `1428.01`.
    ls_invoice-totals-due = `1428.01`.
    DATA(lt_finding) = zabapdoc_cl_adoc_einv_rule=>check( ls_invoice ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_einv=>severity-warning
                                        act = lt_finding[ rule = `BR-CO-17` ]-severity ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_einv=>severity-warning
                                        act = lt_finding[ rule = `BR-S-09` ]-severity ).

    ls_invoice-t_vat[ 1 ]-tax_amount = `229.00`.
    lt_finding = zabapdoc_cl_adoc_einv_rule=>check( ls_invoice ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_einv=>severity-error
                                        act = lt_finding[ rule = `BR-CO-17` ]-severity ).

    " BR-CO-25 is a warning
    ls_invoice = valid( ).
    CLEAR: ls_invoice-due_date, ls_invoice-payment-terms.
    lt_finding = zabapdoc_cl_adoc_einv_rule=>check( ls_invoice ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_einv=>severity-warning
                                        act = lt_finding[ rule = `BR-CO-25` ]-severity ).

    " a remittance information alone is no payment instruction (BR-49)
    ls_invoice = valid( ).
    ls_invoice-payment = VALUE #( remittance = `RE-2027-0001` terms = `30 days net` ).
    lt_finding = zabapdoc_cl_adoc_einv_rule=>check( ls_invoice ).
    cl_abap_unit_assert=>assert_false( xsdbool( line_exists( lt_finding[ rule = `BR-49` ] ) ) ).

  ENDMETHOD.

  METHOD single_breakdown_row.

    " a category with one rate only has exactly one row in the VAT breakdown
    DATA(lt_category) = VALUE string_table( ( `Z` ) ( `E` ) ( `AE` ) ( `K` ) ( `G` ) ( `O` ) ).
    LOOP AT lt_category INTO DATA(lv_category).
      DATA(ls_invoice) = of_category( category = lv_category
                                      rate     = 0 ).
      DATA(ls_vat) = ls_invoice-t_vat[ 1 ].
      INSERT ls_vat INTO TABLE ls_invoice-t_vat.
      assert_breaks( invoice = ls_invoice
                     rule    = |BR-{ COND #( WHEN lv_category = `K` THEN `IC` ELSE lv_category ) }-01| ).
    ENDLOOP.

    " S has one row per rate
    ls_invoice = valid( ).
    ls_vat = VALUE #( category = `S` rate = 7 ).
    INSERT ls_vat INTO TABLE ls_invoice-t_vat.
    DATA(lt_finding) = zabapdoc_cl_adoc_einv_rule=>check( ls_invoice ).
    cl_abap_unit_assert=>assert_false( xsdbool( line_exists( lt_finding[ rule = `BR-S-01` ] ) ) ).

  ENDMETHOD.

ENDCLASS.
