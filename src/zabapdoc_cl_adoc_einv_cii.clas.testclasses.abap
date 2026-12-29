"! The sample invoices: the unit tests compare their XML with the expected files
"! under test/cii/, .github/scripts/einvoice-validate.mjs writes them for the
"! reference validators
CLASS ltcl_samples DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PUBLIC SECTION.

    TYPES:
      BEGIN OF ty_s_sample,
        "! The name of the file, without the extension
        name    TYPE string,
        profile TYPE string,
        invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice,
      END OF ty_s_sample.
    TYPES ty_t_sample TYPE STANDARD TABLE OF ty_s_sample WITH DEFAULT KEY.

    "! Every sample, with the profile it is written in: the three of the unit tests and
    "! at least one per profile and document type
    CLASS-METHODS samples
      RETURNING
        VALUE(result) TYPE ty_t_sample.

    "! The samples of the profiles of ZUGFeRD, CII only - MINIMUM, BASIC WL and BASIC hold
    "! less than the invoice, EXTENDED all of it
    CLASS-METHODS zugferd
      RETURNING
        VALUE(result) TYPE ty_t_sample.

    "! The fields XRechnung asks for and one line - the smallest invoice it accepts
    CLASS-METHODS minimal
      RETURNING
        VALUE(result) TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.

    "! Allowances and charges on the lines and on the document, a price discount
    CLASS-METHODS allowances_charges
      RETURNING
        VALUE(result) TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.

    "! Lines at 19 %, at 7 % and exempt, a prepaid amount
    CLASS-METHODS vat_rates
      RETURNING
        VALUE(result) TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.

    "! An invoice not subject to VAT (category O)
    CLASS-METHODS not_subject
      RETURNING
        VALUE(result) TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.

    "! The expected XML of a sample - generated from the file test/cii/&lt;name&gt;.xml
    CLASS-METHODS expected
      IMPORTING
        name          TYPE string
      RETURNING
        VALUE(result) TYPE string.

ENDCLASS.


CLASS ltcl_samples IMPLEMENTATION.

  METHOD samples.

    " the invoices of the unit tests, with an expected file each
    DATA temp1 TYPE ltcl_samples=>ty_t_sample.
    DATA temp2 LIKE LINE OF temp1.
    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA temp3 TYPE ltcl_samples=>ty_s_sample.
    DATA temp4 TYPE zabapdoc_cl_adoc_einv=>ty_t_preceding.
    DATA temp5 LIKE LINE OF temp4.
    DATA temp6 TYPE ltcl_samples=>ty_s_sample.
    DATA temp7 TYPE zabapdoc_cl_adoc_einv=>ty_t_preceding.
    DATA temp8 LIKE LINE OF temp7.
    DATA temp9 TYPE ltcl_samples=>ty_s_sample.
    DATA temp10 TYPE zabapdoc_cl_adoc_einv=>ty_t_preceding.
    DATA temp11 LIKE LINE OF temp10.
    DATA temp12 TYPE ltcl_samples=>ty_s_sample.
    DATA temp13 TYPE ltcl_samples=>ty_s_sample.
    DATA temp14 LIKE LINE OF ls_invoice-t_line.
    DATA lr_line LIKE REF TO temp14.
    FIELD-SYMBOLS <temp15> LIKE LINE OF ls_invoice-t_line.
    DATA temp16 LIKE sy-tabix.
    FIELD-SYMBOLS <temp1> LIKE LINE OF <temp15>-t_allowance_charge.
    DATA temp15 LIKE sy-tabix.
    FIELD-SYMBOLS <temp17> LIKE LINE OF ls_invoice-t_allowance_charge.
    DATA temp18 LIKE sy-tabix.
    DATA temp19 TYPE ltcl_samples=>ty_s_sample.
    DATA temp20 TYPE ltcl_samples=>ty_s_sample.
    DATA temp21 TYPE ltcl_samples=>ty_s_sample.
    CLEAR temp1.
    temp2-profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung.
    temp2-name = `minimal`.
    temp2-invoice = minimal( ).
    INSERT temp2 INTO TABLE temp1.
    temp2-name = `allowances-charges`.
    temp2-invoice = allowances_charges( ).
    INSERT temp2 INTO TABLE temp1.
    temp2-name = `vat-rates`.
    temp2-invoice = vat_rates( ).
    INSERT temp2 INTO TABLE temp1.
    result = temp1.

    " one per profile and document type more
    ls_invoice = vat_rates( ).
    ls_invoice-number = `RE-2027-0004`.
    CLEAR temp3.
    temp3-name = `en16931-invoice`.
    temp3-profile = zabapdoc_cl_adoc_einv=>profiles-en16931.
    temp3-invoice = ls_invoice.
    INSERT temp3 INTO TABLE result.

    ls_invoice = allowances_charges( ).
    ls_invoice-number = `GS-2027-0001`.
    ls_invoice-type_code = zabapdoc_cl_adoc_einv=>type_codes-credit_note.
    CLEAR temp4.
    temp5-number = `RE-2027-0002`.
    temp5-issue_date = `20270115`.
    INSERT temp5 INTO TABLE temp4.
    ls_invoice-t_preceding = temp4.
    CLEAR temp6.
    temp6-name = `en16931-credit-note`.
    temp6-profile = zabapdoc_cl_adoc_einv=>profiles-en16931.
    temp6-invoice = ls_invoice.
    INSERT temp6 INTO TABLE result.

    ls_invoice = minimal( ).
    ls_invoice-number = `GS-2027-0002`.
    ls_invoice-type_code = zabapdoc_cl_adoc_einv=>type_codes-credit_note.
    CLEAR temp7.
    temp8-number = `RE-2027-0001`.
    temp8-issue_date = `20270115`.
    INSERT temp8 INTO TABLE temp7.
    ls_invoice-t_preceding = temp7.
    CLEAR temp9.
    temp9-name = `xrechnung-credit-note`.
    temp9-profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung.
    temp9-invoice = ls_invoice.
    INSERT temp9 INTO TABLE result.

    " a corrected invoice, it names the one it corrects
    ls_invoice = minimal( ).
    ls_invoice-number = `RE-2027-0006`.
    ls_invoice-type_code = zabapdoc_cl_adoc_einv=>type_codes-corrected.
    CLEAR temp10.
    temp11-number = `RE-2027-0001`.
    temp11-issue_date = `20270115`.
    INSERT temp11 INTO TABLE temp10.
    ls_invoice-t_preceding = temp10.
    CLEAR temp12.
    temp12-name = `xrechnung-corrected`.
    temp12-profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung.
    temp12-invoice = ls_invoice.
    INSERT temp12 INTO TABLE result.

    ls_invoice = vat_rates( ).
    ls_invoice-number = `RE-2027-0007`.
    ls_invoice-type_code = zabapdoc_cl_adoc_einv=>type_codes-self_billed.
    CLEAR temp13.
    temp13-name = `en16931-self-billed`.
    temp13-profile = zabapdoc_cl_adoc_einv=>profiles-en16931.
    temp13-invoice = ls_invoice.
    INSERT temp13 INTO TABLE result.

    " the totals of calculate( ): the lines, allowances and charges without amounts
    ls_invoice = allowances_charges( ).
    ls_invoice-number = `RE-2027-0005`.
    LOOP AT ls_invoice-t_line REFERENCE INTO lr_line.
      CLEAR lr_line->net_amount.
    ENDLOOP.
    temp16 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp15>.
    sy-tabix = temp16.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp15 = sy-tabix.
    READ TABLE <temp15>-t_allowance_charge INDEX 1 ASSIGNING <temp1>.
    sy-tabix = temp15.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp1>-amount = 0.
    temp18 = sy-tabix.
    READ TABLE ls_invoice-t_allowance_charge INDEX 1 ASSIGNING <temp17>.
    sy-tabix = temp18.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp17>-amount = 0.
    CLEAR: ls_invoice-totals, ls_invoice-t_vat.
    CLEAR temp19.
    temp19-name = `xrechnung-calculated`.
    temp19-profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung.
    temp19-invoice = zabapdoc_cl_adoc_einv=>calculate( ls_invoice ).
    INSERT temp19 INTO TABLE result.

    " not subject to VAT: the category O, its rate in the breakdown only
    CLEAR temp20.
    temp20-name = `xrechnung-not-subject`.
    temp20-profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung.
    temp20-invoice = not_subject( ).
    INSERT temp20 INTO TABLE result.

    " the invoice of zabapdoc_cl_adoc_einv_demo, so the reference validators check it
    CLEAR temp21.
    temp21-name = `demo`.
    temp21-profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung.
    temp21-invoice = zabapdoc_cl_adoc_einv_demo=>invoice( ).
    INSERT temp21 INTO TABLE result.

  ENDMETHOD.

  METHOD zugferd.

    " the invoice with three VAT rates in each: what the profile has no place for is left out
    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA temp22 TYPE ltcl_samples=>ty_s_sample.
    DATA temp23 TYPE ltcl_samples=>ty_s_sample.
    DATA temp24 TYPE ltcl_samples=>ty_s_sample.
    DATA temp25 TYPE ltcl_samples=>ty_s_sample.
    ls_invoice = vat_rates( ).
    ls_invoice-number = `RE-2027-0011`.
    CLEAR temp22.
    temp22-name = `minimum`.
    temp22-profile = zabapdoc_cl_adoc_einv=>profiles-minimum.
    temp22-invoice = ls_invoice.
    INSERT temp22
           INTO TABLE result.
    ls_invoice-number = `RE-2027-0012`.
    CLEAR temp23.
    temp23-name = `basic-wl`.
    temp23-profile = zabapdoc_cl_adoc_einv=>profiles-basic_wl.
    temp23-invoice = ls_invoice.
    INSERT temp23
           INTO TABLE result.
    ls_invoice-number = `RE-2027-0013`.
    CLEAR temp24.
    temp24-name = `basic`.
    temp24-profile = zabapdoc_cl_adoc_einv=>profiles-basic.
    temp24-invoice = ls_invoice.
    INSERT temp24
           INTO TABLE result.
    " EXTENDED: the invoice with allowances and charges, all of it
    ls_invoice = allowances_charges( ).
    ls_invoice-number = `RE-2027-0014`.
    CLEAR temp25.
    temp25-name = `extended`.
    temp25-profile = zabapdoc_cl_adoc_einv=>profiles-extended.
    temp25-invoice = ls_invoice.
    INSERT temp25
           INTO TABLE result.

  ENDMETHOD.

  METHOD minimal.
    DATA temp1 TYPE zabapdoc_cl_adoc_einv=>ty_t_account.
    DATA temp2 LIKE LINE OF temp1.
    DATA temp16 TYPE zabapdoc_cl_adoc_einv=>ty_t_vat.
    DATA temp17 LIKE LINE OF temp16.
    DATA temp18 TYPE zabapdoc_cl_adoc_einv=>ty_t_line.
    DATA temp19 LIKE LINE OF temp18.

    CLEAR result.
    result-number = `RE-2027-0001`.
    result-issue_date = `20270115`.
    result-type_code = zabapdoc_cl_adoc_einv=>type_codes-invoice.
    result-currency = `EUR`.
    result-due_date = `20270214`.
    result-buyer_reference = `04011000-12345-34`.
    CLEAR result-seller.
    result-seller-name = `ACME GmbH`.
    result-seller-vat_id = `DE123456789`.
    CLEAR result-seller-electronic_address.
    result-seller-electronic_address-id = `invoice@acme.example`.
    result-seller-electronic_address-scheme = `EM`.
    CLEAR result-seller-address.
    result-seller-address-line1 = `Example Street 1`.
    result-seller-address-city = `Berlin`.
    result-seller-address-post_code = `10115`.
    result-seller-address-country = `DE`.
    CLEAR result-seller-contact.
    result-seller-contact-name = `Accounts receivable`.
    result-seller-contact-phone = `+49 30 1234567`.
    result-seller-contact-email = `ar@acme.example`.
    CLEAR result-buyer.
    result-buyer-name = `Example AG`.
    CLEAR result-buyer-electronic_address.
    result-buyer-electronic_address-id = `invoices@example.example`.
    result-buyer-electronic_address-scheme = `EM`.
    CLEAR result-buyer-address.
    result-buyer-address-line1 = `Sample Road 2`.
    result-buyer-address-city = `Hamburg`.
    result-buyer-address-post_code = `20095`.
    result-buyer-address-country = `DE`.
    CLEAR result-delivery.
    result-delivery-date = `20270110`.
    CLEAR result-payment.
    result-payment-means_code = `58`.
    CLEAR temp1.
    temp2-id = `DE91100000000123456789`.
    INSERT temp2 INTO TABLE temp1.
    result-payment-t_account = temp1.
    result-payment-terms = `Payable within 30 days net`.
    CLEAR result-totals.
    result-totals-line_total = `1200.00`.
    result-totals-net_total = `1200.00`.
    result-totals-vat_total = `228.00`.
    result-totals-gross_total = `1428.00`.
    result-totals-due = `1428.00`.
    CLEAR temp16.
    temp17-taxable_amount = `1200.00`.
    temp17-tax_amount = `228.00`.
    temp17-category = `S`.
    temp17-rate = 19.
    INSERT temp17 INTO TABLE temp16.
    result-t_vat = temp16.
    CLEAR temp18.
    temp19-id = `1`.
    temp19-name = `Pump`.
    temp19-quantity = 12.
    temp19-unit = `C62`.
    temp19-net_price = `100.00`.
    temp19-net_amount = `1200.00`.
    temp19-vat_category = `S`.
    temp19-vat_rate = 19.
    INSERT temp19 INTO TABLE temp18.
    result-t_line = temp18.

  ENDMETHOD.

  METHOD allowances_charges.
    DATA temp26 TYPE zabapdoc_cl_adoc_einv=>ty_t_line.
    DATA temp27 LIKE LINE OF temp26.
    DATA temp20 TYPE zabapdoc_cl_adoc_einv=>ty_t_line_allowance_charge.
    DATA temp21 LIKE LINE OF temp20.
    DATA temp22 TYPE zabapdoc_cl_adoc_einv=>ty_t_line_allowance_charge.
    DATA temp23 LIKE LINE OF temp22.
    DATA temp28 TYPE zabapdoc_cl_adoc_einv=>ty_t_allowance_charge.
    DATA temp29 LIKE LINE OF temp28.
    DATA temp30 TYPE zabapdoc_cl_adoc_einv=>ty_t_vat.
    DATA temp31 LIKE LINE OF temp30.

    result = minimal( ).
    result-number = `RE-2027-0002`.
    CLEAR temp26.
    CLEAR temp27.
    temp27-id = `1`.
    temp27-name = `Screw M8`.
    temp27-description = `Steel, zinc plated`.
    temp27-seller_item_id = `S-M8`.
    temp27-quantity = 10.
    temp27-unit = `H87`.
    temp27-gross_price = `52.00`.
    temp27-price_discount = `2.00`.
    temp27-net_price = `50.00`.
    CLEAR temp20.
    temp21-charge = abap_false.
    temp21-amount = `25.00`.
    temp21-base_amount = `500.00`.
    temp21-percent = 5.
    temp21-reason = `Volume discount`.
    temp21-reason_code = `95`.
    INSERT temp21 INTO TABLE temp20.
    temp27-t_allowance_charge = temp20.
    temp27-net_amount = `475.00`.
    temp27-vat_category = `S`.
    temp27-vat_rate = 19.
    INSERT temp27 INTO TABLE temp26.
    CLEAR temp27.
    temp27-id = `2`.
    temp27-name = `Assembly`.
    temp27-quantity = 2.
    temp27-unit = `HUR`.
    temp27-net_price = `120.00`.
    CLEAR temp22.
    temp23-charge = abap_true.
    temp23-amount = `10.00`.
    temp23-reason = `Travel`.
    temp23-reason_code = `ABK`.
    INSERT temp23 INTO TABLE temp22.
    temp27-t_allowance_charge = temp22.
    temp27-net_amount = `250.00`.
    temp27-vat_category = `S`.
    temp27-vat_rate = 19.
    INSERT temp27 INTO TABLE temp26.
    result-t_line = temp26.
    CLEAR temp28.
    CLEAR temp29.
    temp29-charge = abap_false.
    temp29-amount = `72.50`.
    temp29-base_amount = `725.00`.
    temp29-percent = 10.
    temp29-vat_category = `S`.
    temp29-vat_rate = 19.
    temp29-reason = `Discount`.
    temp29-reason_code = `95`.
    INSERT temp29 INTO TABLE temp28.
    CLEAR temp29.
    temp29-charge = abap_true.
    temp29-amount = `15.00`.
    temp29-vat_category = `S`.
    temp29-vat_rate = 19.
    temp29-reason = `Freight`.
    temp29-reason_code = `FC`.
    INSERT temp29 INTO TABLE temp28.
    result-t_allowance_charge = temp28.
    CLEAR result-totals.
    result-totals-line_total = `725.00`.
    result-totals-allowance_total = `72.50`.
    result-totals-charge_total = `15.00`.
    result-totals-net_total = `667.50`.
    result-totals-vat_total = `126.83`.
    result-totals-gross_total = `794.33`.
    result-totals-due = `794.33`.
    CLEAR temp30.
    temp31-taxable_amount = `667.50`.
    temp31-tax_amount = `126.83`.
    temp31-category = `S`.
    temp31-rate = 19.
    INSERT temp31 INTO TABLE temp30.
    result-t_vat = temp30.

  ENDMETHOD.

  METHOD vat_rates.
    DATA temp32 TYPE zabapdoc_cl_adoc_einv=>ty_t_line.
    DATA temp33 LIKE LINE OF temp32.
    DATA temp34 TYPE zabapdoc_cl_adoc_einv=>ty_t_vat.
    DATA temp35 LIKE LINE OF temp34.

    result = minimal( ).
    result-number = `RE-2027-0003`.
    CLEAR temp32.
    temp33-id = `1`.
    temp33-name = `Pump`.
    temp33-quantity = 1.
    temp33-unit = `C62`.
    temp33-net_price = `100.00`.
    temp33-net_amount = `100.00`.
    temp33-vat_category = `S`.
    temp33-vat_rate = 19.
    INSERT temp33 INTO TABLE temp32.
    temp33-id = `2`.
    temp33-name = `Manual`.
    temp33-quantity = 3.
    temp33-unit = `C62`.
    temp33-net_price = `20.00`.
    temp33-net_amount = `60.00`.
    temp33-vat_category = `S`.
    temp33-vat_rate = 7.
    INSERT temp33 INTO TABLE temp32.
    temp33-id = `3`.
    temp33-name = `Training`.
    temp33-quantity = 1.
    temp33-unit = `C62`.
    temp33-net_price = `50.00`.
    temp33-net_amount = `50.00`.
    temp33-vat_category = `E`.
    temp33-vat_rate = 0.
    INSERT temp33 INTO TABLE temp32.
    result-t_line = temp32.
    CLEAR temp34.
    CLEAR temp35.
    temp35-taxable_amount = `100.00`.
    temp35-tax_amount = `19.00`.
    temp35-category = `S`.
    temp35-rate = 19.
    INSERT temp35 INTO TABLE temp34.
    CLEAR temp35.
    temp35-taxable_amount = `60.00`.
    temp35-tax_amount = `4.20`.
    temp35-category = `S`.
    temp35-rate = 7.
    INSERT temp35 INTO TABLE temp34.
    CLEAR temp35.
    temp35-taxable_amount = `50.00`.
    temp35-tax_amount = `0.00`.
    temp35-category = `E`.
    temp35-rate = 0.
    temp35-exemption_reason = `Exempt training service`.
    INSERT temp35 INTO TABLE temp34.
    result-t_vat = temp34.
    CLEAR result-totals.
    result-totals-line_total = `210.00`.
    result-totals-net_total = `210.00`.
    result-totals-vat_total = `23.20`.
    result-totals-gross_total = `233.20`.
    result-totals-paid = `50.00`.
    result-totals-due = `183.20`.

  ENDMETHOD.

  METHOD not_subject.
    FIELD-SYMBOLS <temp36> LIKE LINE OF result-t_line.
    DATA temp37 LIKE sy-tabix.
    FIELD-SYMBOLS <temp38> LIKE LINE OF result-t_line.
    DATA temp39 LIKE sy-tabix.
    DATA temp40 TYPE zabapdoc_cl_adoc_einv=>ty_t_vat.
    DATA temp41 LIKE LINE OF temp40.

    result = minimal( ).
    result-number = `RE-2027-0006`.
    " no VAT identifier (BR-O-02), so the seller is identified by its registration (BR-CO-26)
    CLEAR result-seller-vat_id.
    result-seller-tax_id = `123/456/789`.
    CLEAR result-seller-legal_id.
    result-seller-legal_id-id = `HRB 12345`.
    temp37 = sy-tabix.
    READ TABLE result-t_line INDEX 1 ASSIGNING <temp36>.
    sy-tabix = temp37.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp36>-vat_category = `O`.
    temp39 = sy-tabix.
    READ TABLE result-t_line INDEX 1 ASSIGNING <temp38>.
    sy-tabix = temp39.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp38>-vat_rate = 0.
    CLEAR temp40.
    temp41-taxable_amount = `1200.00`.
    temp41-category = `O`.
    temp41-exemption_reason = `Not subject to VAT`.
    INSERT temp41 INTO TABLE temp40.
    result-t_vat = temp40.
    CLEAR result-totals.
    result-totals-line_total = `1200.00`.
    result-totals-net_total = `1200.00`.
    result-totals-gross_total = `1200.00`.
    result-totals-due = `1200.00`.

  ENDMETHOD.

  METHOD expected.

    " BEGIN GENERATED - npm run expected writes this from test/cii/*.xml
    CASE name.
      WHEN `allowances-charges`.
        result = `<?xml version="1.0" encoding="UTF-8"?>` && |\n|.
        result = result && `<rsm:CrossIndustryInvoice xmlns:rsm="urn:un:unece:uncefact:data:standard:CrossIndustryInvoice:100" xmlns:ram="urn:un:une`.
        result = result && `ce:uncefact:data:standard:ReusableAggregateBusinessInformationEntity:100" xmlns:qdt="urn:un:unece:uncefact:data:standard`.
        result = result && `:QualifiedDataType:100" xmlns:udt="urn:un:unece:uncefact:data:standard:UnqualifiedDataType:100">` && |\n|.
        result = result && `  <rsm:ExchangedDocumentContext>` && |\n|.
        result = result && `    <ram:BusinessProcessSpecifiedDocumentContextParameter>` && |\n|.
        result = result && `      <ram:ID>urn:fdc:peppol.eu:2017:poacc:billing:01:1.0</ram:ID>` && |\n|.
        result = result && `    </ram:BusinessProcessSpecifiedDocumentContextParameter>` && |\n|.
        result = result && `    <ram:GuidelineSpecifiedDocumentContextParameter>` && |\n|.
        result = result && `      <ram:ID>urn:cen.eu:en16931:2017#compliant#urn:xeinkauf.de:kosit:xrechnung_3.0</ram:ID>` && |\n|.
        result = result && `    </ram:GuidelineSpecifiedDocumentContextParameter>` && |\n|.
        result = result && `  </rsm:ExchangedDocumentContext>` && |\n|.
        result = result && `  <rsm:ExchangedDocument>` && |\n|.
        result = result && `    <ram:ID>RE-2027-0002</ram:ID>` && |\n|.
        result = result && `    <ram:TypeCode>380</ram:TypeCode>` && |\n|.
        result = result && `    <ram:IssueDateTime>` && |\n|.
        result = result && `      <udt:DateTimeString format="102">20270115</udt:DateTimeString>` && |\n|.
        result = result && `    </ram:IssueDateTime>` && |\n|.
        result = result && `  </rsm:ExchangedDocument>` && |\n|.
        result = result && `  <rsm:SupplyChainTradeTransaction>` && |\n|.
        result = result && `    <ram:IncludedSupplyChainTradeLineItem>` && |\n|.
        result = result && `      <ram:AssociatedDocumentLineDocument>` && |\n|.
        result = result && `        <ram:LineID>1</ram:LineID>` && |\n|.
        result = result && `      </ram:AssociatedDocumentLineDocument>` && |\n|.
        result = result && `      <ram:SpecifiedTradeProduct>` && |\n|.
        result = result && `        <ram:SellerAssignedID>S-M8</ram:SellerAssignedID>` && |\n|.
        result = result && `        <ram:Name>Screw M8</ram:Name>` && |\n|.
        result = result && `        <ram:Description>Steel, zinc plated</ram:Description>` && |\n|.
        result = result && `      </ram:SpecifiedTradeProduct>` && |\n|.
        result = result && `      <ram:SpecifiedLineTradeAgreement>` && |\n|.
        result = result && `        <ram:GrossPriceProductTradePrice>` && |\n|.
        result = result && `          <ram:ChargeAmount>52</ram:ChargeAmount>` && |\n|.
        result = result && `          <ram:AppliedTradeAllowanceCharge>` && |\n|.
        result = result && `            <ram:ChargeIndicator>` && |\n|.
        result = result && `              <udt:Indicator>false</udt:Indicator>` && |\n|.
        result = result && `            </ram:ChargeIndicator>` && |\n|.
        result = result && `            <ram:ActualAmount>2</ram:ActualAmount>` && |\n|.
        result = result && `          </ram:AppliedTradeAllowanceCharge>` && |\n|.
        result = result && `        </ram:GrossPriceProductTradePrice>` && |\n|.
        result = result && `        <ram:NetPriceProductTradePrice>` && |\n|.
        result = result && `          <ram:ChargeAmount>50</ram:ChargeAmount>` && |\n|.
        result = result && `        </ram:NetPriceProductTradePrice>` && |\n|.
        result = result && `      </ram:SpecifiedLineTradeAgreement>` && |\n|.
        result = result && `      <ram:SpecifiedLineTradeDelivery>` && |\n|.
        result = result && `        <ram:BilledQuantity unitCode="H87">10</ram:BilledQuantity>` && |\n|.
        result = result && `      </ram:SpecifiedLineTradeDelivery>` && |\n|.
        result = result && `      <ram:SpecifiedLineTradeSettlement>` && |\n|.
        result = result && `        <ram:ApplicableTradeTax>` && |\n|.
        result = result && `          <ram:TypeCode>VAT</ram:TypeCode>` && |\n|.
        result = result && `          <ram:CategoryCode>S</ram:CategoryCode>` && |\n|.
        result = result && `          <ram:RateApplicablePercent>19</ram:RateApplicablePercent>` && |\n|.
        result = result && `        </ram:ApplicableTradeTax>` && |\n|.
        result = result && `        <ram:SpecifiedTradeAllowanceCharge>` && |\n|.
        result = result && `          <ram:ChargeIndicator>` && |\n|.
        result = result && `            <udt:Indicator>false</udt:Indicator>` && |\n|.
        result = result && `          </ram:ChargeIndicator>` && |\n|.
        result = result && `          <ram:CalculationPercent>5</ram:CalculationPercent>` && |\n|.
        result = result && `          <ram:BasisAmount>500.00</ram:BasisAmount>` && |\n|.
        result = result && `          <ram:ActualAmount>25.00</ram:ActualAmount>` && |\n|.
        result = result && `          <ram:ReasonCode>95</ram:ReasonCode>` && |\n|.
        result = result && `          <ram:Reason>Volume discount</ram:Reason>` && |\n|.
        result = result && `        </ram:SpecifiedTradeAllowanceCharge>` && |\n|.
        result = result && `        <ram:SpecifiedTradeSettlementLineMonetarySummation>` && |\n|.
        result = result && `          <ram:LineTotalAmount>475.00</ram:LineTotalAmount>` && |\n|.
        result = result && `        </ram:SpecifiedTradeSettlementLineMonetarySummation>` && |\n|.
        result = result && `      </ram:SpecifiedLineTradeSettlement>` && |\n|.
        result = result && `    </ram:IncludedSupplyChainTradeLineItem>` && |\n|.
        result = result && `    <ram:IncludedSupplyChainTradeLineItem>` && |\n|.
        result = result && `      <ram:AssociatedDocumentLineDocument>` && |\n|.
        result = result && `        <ram:LineID>2</ram:LineID>` && |\n|.
        result = result && `      </ram:AssociatedDocumentLineDocument>` && |\n|.
        result = result && `      <ram:SpecifiedTradeProduct>` && |\n|.
        result = result && `        <ram:Name>Assembly</ram:Name>` && |\n|.
        result = result && `      </ram:SpecifiedTradeProduct>` && |\n|.
        result = result && `      <ram:SpecifiedLineTradeAgreement>` && |\n|.
        result = result && `        <ram:NetPriceProductTradePrice>` && |\n|.
        result = result && `          <ram:ChargeAmount>120</ram:ChargeAmount>` && |\n|.
        result = result && `        </ram:NetPriceProductTradePrice>` && |\n|.
        result = result && `      </ram:SpecifiedLineTradeAgreement>` && |\n|.
        result = result && `      <ram:SpecifiedLineTradeDelivery>` && |\n|.
        result = result && `        <ram:BilledQuantity unitCode="HUR">2</ram:BilledQuantity>` && |\n|.
        result = result && `      </ram:SpecifiedLineTradeDelivery>` && |\n|.
        result = result && `      <ram:SpecifiedLineTradeSettlement>` && |\n|.
        result = result && `        <ram:ApplicableTradeTax>` && |\n|.
        result = result && `          <ram:TypeCode>VAT</ram:TypeCode>` && |\n|.
        result = result && `          <ram:CategoryCode>S</ram:CategoryCode>` && |\n|.
        result = result && `          <ram:RateApplicablePercent>19</ram:RateApplicablePercent>` && |\n|.
        result = result && `        </ram:ApplicableTradeTax>` && |\n|.
        result = result && `        <ram:SpecifiedTradeAllowanceCharge>` && |\n|.
        result = result && `          <ram:ChargeIndicator>` && |\n|.
        result = result && `            <udt:Indicator>true</udt:Indicator>` && |\n|.
        result = result && `          </ram:ChargeIndicator>` && |\n|.
        result = result && `          <ram:ActualAmount>10.00</ram:ActualAmount>` && |\n|.
        result = result && `          <ram:ReasonCode>ABK</ram:ReasonCode>` && |\n|.
        result = result && `          <ram:Reason>Travel</ram:Reason>` && |\n|.
        result = result && `        </ram:SpecifiedTradeAllowanceCharge>` && |\n|.
        result = result && `        <ram:SpecifiedTradeSettlementLineMonetarySummation>` && |\n|.
        result = result && `          <ram:LineTotalAmount>250.00</ram:LineTotalAmount>` && |\n|.
        result = result && `        </ram:SpecifiedTradeSettlementLineMonetarySummation>` && |\n|.
        result = result && `      </ram:SpecifiedLineTradeSettlement>` && |\n|.
        result = result && `    </ram:IncludedSupplyChainTradeLineItem>` && |\n|.
        result = result && `    <ram:ApplicableHeaderTradeAgreement>` && |\n|.
        result = result && `      <ram:BuyerReference>04011000-12345-34</ram:BuyerReference>` && |\n|.
        result = result && `      <ram:SellerTradeParty>` && |\n|.
        result = result && `        <ram:Name>ACME GmbH</ram:Name>` && |\n|.
        result = result && `        <ram:DefinedTradeContact>` && |\n|.
        result = result && `          <ram:PersonName>Accounts receivable</ram:PersonName>` && |\n|.
        result = result && `          <ram:TelephoneUniversalCommunication>` && |\n|.
        result = result && `            <ram:CompleteNumber>+49 30 1234567</ram:CompleteNumber>` && |\n|.
        result = result && `          </ram:TelephoneUniversalCommunication>` && |\n|.
        result = result && `          <ram:EmailURIUniversalCommunication>` && |\n|.
        result = result && `            <ram:URIID>ar@acme.example</ram:URIID>` && |\n|.
        result = result && `          </ram:EmailURIUniversalCommunication>` && |\n|.
        result = result && `        </ram:DefinedTradeContact>` && |\n|.
        result = result && `        <ram:PostalTradeAddress>` && |\n|.
        result = result && `          <ram:PostcodeCode>10115</ram:PostcodeCode>` && |\n|.
        result = result && `          <ram:LineOne>Example Street 1</ram:LineOne>` && |\n|.
        result = result && `          <ram:CityName>Berlin</ram:CityName>` && |\n|.
        result = result && `          <ram:CountryID>DE</ram:CountryID>` && |\n|.
        result = result && `        </ram:PostalTradeAddress>` && |\n|.
        result = result && `        <ram:URIUniversalCommunication>` && |\n|.
        result = result && `          <ram:URIID schemeID="EM">invoice@acme.example</ram:URIID>` && |\n|.
        result = result && `        </ram:URIUniversalCommunication>` && |\n|.
        result = result && `        <ram:SpecifiedTaxRegistration>` && |\n|.
        result = result && `          <ram:ID schemeID="VA">DE123456789</ram:ID>` && |\n|.
        result = result && `        </ram:SpecifiedTaxRegistration>` && |\n|.
        result = result && `      </ram:SellerTradeParty>` && |\n|.
        result = result && `      <ram:BuyerTradeParty>` && |\n|.
        result = result && `        <ram:Name>Example AG</ram:Name>` && |\n|.
        result = result && `        <ram:PostalTradeAddress>` && |\n|.
        result = result && `          <ram:PostcodeCode>20095</ram:PostcodeCode>` && |\n|.
        result = result && `          <ram:LineOne>Sample Road 2</ram:LineOne>` && |\n|.
        result = result && `          <ram:CityName>Hamburg</ram:CityName>` && |\n|.
        result = result && `          <ram:CountryID>DE</ram:CountryID>` && |\n|.
        result = result && `        </ram:PostalTradeAddress>` && |\n|.
        result = result && `        <ram:URIUniversalCommunication>` && |\n|.
        result = result && `          <ram:URIID schemeID="EM">invoices@example.example</ram:URIID>` && |\n|.
        result = result && `        </ram:URIUniversalCommunication>` && |\n|.
        result = result && `      </ram:BuyerTradeParty>` && |\n|.
        result = result && `    </ram:ApplicableHeaderTradeAgreement>` && |\n|.
        result = result && `    <ram:ApplicableHeaderTradeDelivery>` && |\n|.
        result = result && `      <ram:ActualDeliverySupplyChainEvent>` && |\n|.
        result = result && `        <ram:OccurrenceDateTime>` && |\n|.
        result = result && `          <udt:DateTimeString format="102">20270110</udt:DateTimeString>` && |\n|.
        result = result && `        </ram:OccurrenceDateTime>` && |\n|.
        result = result && `      </ram:ActualDeliverySupplyChainEvent>` && |\n|.
        result = result && `    </ram:ApplicableHeaderTradeDelivery>` && |\n|.
        result = result && `    <ram:ApplicableHeaderTradeSettlement>` && |\n|.
        result = result && `      <ram:InvoiceCurrencyCode>EUR</ram:InvoiceCurrencyCode>` && |\n|.
        result = result && `      <ram:SpecifiedTradeSettlementPaymentMeans>` && |\n|.
        result = result && `        <ram:TypeCode>58</ram:TypeCode>` && |\n|.
        result = result && `        <ram:PayeePartyCreditorFinancialAccount>` && |\n|.
        result = result && `          <ram:IBANID>DE91100000000123456789</ram:IBANID>` && |\n|.
        result = result && `        </ram:PayeePartyCreditorFinancialAccount>` && |\n|.
        result = result && `      </ram:SpecifiedTradeSettlementPaymentMeans>` && |\n|.
        result = result && `      <ram:ApplicableTradeTax>` && |\n|.
        result = result && `        <ram:CalculatedAmount>126.83</ram:CalculatedAmount>` && |\n|.
        result = result && `        <ram:TypeCode>VAT</ram:TypeCode>` && |\n|.
        result = result && `        <ram:BasisAmount>667.50</ram:BasisAmount>` && |\n|.
        result = result && `        <ram:CategoryCode>S</ram:CategoryCode>` && |\n|.
        result = result && `        <ram:RateApplicablePercent>19</ram:RateApplicablePercent>` && |\n|.
        result = result && `      </ram:ApplicableTradeTax>` && |\n|.
        result = result && `      <ram:SpecifiedTradeAllowanceCharge>` && |\n|.
        result = result && `        <ram:ChargeIndicator>` && |\n|.
        result = result && `          <udt:Indicator>false</udt:Indicator>` && |\n|.
        result = result && `        </ram:ChargeIndicator>` && |\n|.
        result = result && `        <ram:CalculationPercent>10</ram:CalculationPercent>` && |\n|.
        result = result && `        <ram:BasisAmount>725.00</ram:BasisAmount>` && |\n|.
        result = result && `        <ram:ActualAmount>72.50</ram:ActualAmount>` && |\n|.
        result = result && `        <ram:ReasonCode>95</ram:ReasonCode>` && |\n|.
        result = result && `        <ram:Reason>Discount</ram:Reason>` && |\n|.
        result = result && `        <ram:CategoryTradeTax>` && |\n|.
        result = result && `          <ram:TypeCode>VAT</ram:TypeCode>` && |\n|.
        result = result && `          <ram:CategoryCode>S</ram:CategoryCode>` && |\n|.
        result = result && `          <ram:RateApplicablePercent>19</ram:RateApplicablePercent>` && |\n|.
        result = result && `        </ram:CategoryTradeTax>` && |\n|.
        result = result && `      </ram:SpecifiedTradeAllowanceCharge>` && |\n|.
        result = result && `      <ram:SpecifiedTradeAllowanceCharge>` && |\n|.
        result = result && `        <ram:ChargeIndicator>` && |\n|.
        result = result && `          <udt:Indicator>true</udt:Indicator>` && |\n|.
        result = result && `        </ram:ChargeIndicator>` && |\n|.
        result = result && `        <ram:ActualAmount>15.00</ram:ActualAmount>` && |\n|.
        result = result && `        <ram:ReasonCode>FC</ram:ReasonCode>` && |\n|.
        result = result && `        <ram:Reason>Freight</ram:Reason>` && |\n|.
        result = result && `        <ram:CategoryTradeTax>` && |\n|.
        result = result && `          <ram:TypeCode>VAT</ram:TypeCode>` && |\n|.
        result = result && `          <ram:CategoryCode>S</ram:CategoryCode>` && |\n|.
        result = result && `          <ram:RateApplicablePercent>19</ram:RateApplicablePercent>` && |\n|.
        result = result && `        </ram:CategoryTradeTax>` && |\n|.
        result = result && `      </ram:SpecifiedTradeAllowanceCharge>` && |\n|.
        result = result && `      <ram:SpecifiedTradePaymentTerms>` && |\n|.
        result = result && `        <ram:Description>Payable within 30 days net</ram:Description>` && |\n|.
        result = result && `        <ram:DueDateDateTime>` && |\n|.
        result = result && `          <udt:DateTimeString format="102">20270214</udt:DateTimeString>` && |\n|.
        result = result && `        </ram:DueDateDateTime>` && |\n|.
        result = result && `      </ram:SpecifiedTradePaymentTerms>` && |\n|.
        result = result && `      <ram:SpecifiedTradeSettlementHeaderMonetarySummation>` && |\n|.
        result = result && `        <ram:LineTotalAmount>725.00</ram:LineTotalAmount>` && |\n|.
        result = result && `        <ram:ChargeTotalAmount>15.00</ram:ChargeTotalAmount>` && |\n|.
        result = result && `        <ram:AllowanceTotalAmount>72.50</ram:AllowanceTotalAmount>` && |\n|.
        result = result && `        <ram:TaxBasisTotalAmount>667.50</ram:TaxBasisTotalAmount>` && |\n|.
        result = result && `        <ram:TaxTotalAmount currencyID="EUR">126.83</ram:TaxTotalAmount>` && |\n|.
        result = result && `        <ram:GrandTotalAmount>794.33</ram:GrandTotalAmount>` && |\n|.
        result = result && `        <ram:DuePayableAmount>794.33</ram:DuePayableAmount>` && |\n|.
        result = result && `      </ram:SpecifiedTradeSettlementHeaderMonetarySummation>` && |\n|.
        result = result && `    </ram:ApplicableHeaderTradeSettlement>` && |\n|.
        result = result && `  </rsm:SupplyChainTradeTransaction>` && |\n|.
        result = result && `</rsm:CrossIndustryInvoice>` && |\n|.
      WHEN `minimal`.
        result = `<?xml version="1.0" encoding="UTF-8"?>` && |\n|.
        result = result && `<rsm:CrossIndustryInvoice xmlns:rsm="urn:un:unece:uncefact:data:standard:CrossIndustryInvoice:100" xmlns:ram="urn:un:une`.
        result = result && `ce:uncefact:data:standard:ReusableAggregateBusinessInformationEntity:100" xmlns:qdt="urn:un:unece:uncefact:data:standard`.
        result = result && `:QualifiedDataType:100" xmlns:udt="urn:un:unece:uncefact:data:standard:UnqualifiedDataType:100">` && |\n|.
        result = result && `  <rsm:ExchangedDocumentContext>` && |\n|.
        result = result && `    <ram:BusinessProcessSpecifiedDocumentContextParameter>` && |\n|.
        result = result && `      <ram:ID>urn:fdc:peppol.eu:2017:poacc:billing:01:1.0</ram:ID>` && |\n|.
        result = result && `    </ram:BusinessProcessSpecifiedDocumentContextParameter>` && |\n|.
        result = result && `    <ram:GuidelineSpecifiedDocumentContextParameter>` && |\n|.
        result = result && `      <ram:ID>urn:cen.eu:en16931:2017#compliant#urn:xeinkauf.de:kosit:xrechnung_3.0</ram:ID>` && |\n|.
        result = result && `    </ram:GuidelineSpecifiedDocumentContextParameter>` && |\n|.
        result = result && `  </rsm:ExchangedDocumentContext>` && |\n|.
        result = result && `  <rsm:ExchangedDocument>` && |\n|.
        result = result && `    <ram:ID>RE-2027-0001</ram:ID>` && |\n|.
        result = result && `    <ram:TypeCode>380</ram:TypeCode>` && |\n|.
        result = result && `    <ram:IssueDateTime>` && |\n|.
        result = result && `      <udt:DateTimeString format="102">20270115</udt:DateTimeString>` && |\n|.
        result = result && `    </ram:IssueDateTime>` && |\n|.
        result = result && `  </rsm:ExchangedDocument>` && |\n|.
        result = result && `  <rsm:SupplyChainTradeTransaction>` && |\n|.
        result = result && `    <ram:IncludedSupplyChainTradeLineItem>` && |\n|.
        result = result && `      <ram:AssociatedDocumentLineDocument>` && |\n|.
        result = result && `        <ram:LineID>1</ram:LineID>` && |\n|.
        result = result && `      </ram:AssociatedDocumentLineDocument>` && |\n|.
        result = result && `      <ram:SpecifiedTradeProduct>` && |\n|.
        result = result && `        <ram:Name>Pump</ram:Name>` && |\n|.
        result = result && `      </ram:SpecifiedTradeProduct>` && |\n|.
        result = result && `      <ram:SpecifiedLineTradeAgreement>` && |\n|.
        result = result && `        <ram:NetPriceProductTradePrice>` && |\n|.
        result = result && `          <ram:ChargeAmount>100</ram:ChargeAmount>` && |\n|.
        result = result && `        </ram:NetPriceProductTradePrice>` && |\n|.
        result = result && `      </ram:SpecifiedLineTradeAgreement>` && |\n|.
        result = result && `      <ram:SpecifiedLineTradeDelivery>` && |\n|.
        result = result && `        <ram:BilledQuantity unitCode="C62">12</ram:BilledQuantity>` && |\n|.
        result = result && `      </ram:SpecifiedLineTradeDelivery>` && |\n|.
        result = result && `      <ram:SpecifiedLineTradeSettlement>` && |\n|.
        result = result && `        <ram:ApplicableTradeTax>` && |\n|.
        result = result && `          <ram:TypeCode>VAT</ram:TypeCode>` && |\n|.
        result = result && `          <ram:CategoryCode>S</ram:CategoryCode>` && |\n|.
        result = result && `          <ram:RateApplicablePercent>19</ram:RateApplicablePercent>` && |\n|.
        result = result && `        </ram:ApplicableTradeTax>` && |\n|.
        result = result && `        <ram:SpecifiedTradeSettlementLineMonetarySummation>` && |\n|.
        result = result && `          <ram:LineTotalAmount>1200.00</ram:LineTotalAmount>` && |\n|.
        result = result && `        </ram:SpecifiedTradeSettlementLineMonetarySummation>` && |\n|.
        result = result && `      </ram:SpecifiedLineTradeSettlement>` && |\n|.
        result = result && `    </ram:IncludedSupplyChainTradeLineItem>` && |\n|.
        result = result && `    <ram:ApplicableHeaderTradeAgreement>` && |\n|.
        result = result && `      <ram:BuyerReference>04011000-12345-34</ram:BuyerReference>` && |\n|.
        result = result && `      <ram:SellerTradeParty>` && |\n|.
        result = result && `        <ram:Name>ACME GmbH</ram:Name>` && |\n|.
        result = result && `        <ram:DefinedTradeContact>` && |\n|.
        result = result && `          <ram:PersonName>Accounts receivable</ram:PersonName>` && |\n|.
        result = result && `          <ram:TelephoneUniversalCommunication>` && |\n|.
        result = result && `            <ram:CompleteNumber>+49 30 1234567</ram:CompleteNumber>` && |\n|.
        result = result && `          </ram:TelephoneUniversalCommunication>` && |\n|.
        result = result && `          <ram:EmailURIUniversalCommunication>` && |\n|.
        result = result && `            <ram:URIID>ar@acme.example</ram:URIID>` && |\n|.
        result = result && `          </ram:EmailURIUniversalCommunication>` && |\n|.
        result = result && `        </ram:DefinedTradeContact>` && |\n|.
        result = result && `        <ram:PostalTradeAddress>` && |\n|.
        result = result && `          <ram:PostcodeCode>10115</ram:PostcodeCode>` && |\n|.
        result = result && `          <ram:LineOne>Example Street 1</ram:LineOne>` && |\n|.
        result = result && `          <ram:CityName>Berlin</ram:CityName>` && |\n|.
        result = result && `          <ram:CountryID>DE</ram:CountryID>` && |\n|.
        result = result && `        </ram:PostalTradeAddress>` && |\n|.
        result = result && `        <ram:URIUniversalCommunication>` && |\n|.
        result = result && `          <ram:URIID schemeID="EM">invoice@acme.example</ram:URIID>` && |\n|.
        result = result && `        </ram:URIUniversalCommunication>` && |\n|.
        result = result && `        <ram:SpecifiedTaxRegistration>` && |\n|.
        result = result && `          <ram:ID schemeID="VA">DE123456789</ram:ID>` && |\n|.
        result = result && `        </ram:SpecifiedTaxRegistration>` && |\n|.
        result = result && `      </ram:SellerTradeParty>` && |\n|.
        result = result && `      <ram:BuyerTradeParty>` && |\n|.
        result = result && `        <ram:Name>Example AG</ram:Name>` && |\n|.
        result = result && `        <ram:PostalTradeAddress>` && |\n|.
        result = result && `          <ram:PostcodeCode>20095</ram:PostcodeCode>` && |\n|.
        result = result && `          <ram:LineOne>Sample Road 2</ram:LineOne>` && |\n|.
        result = result && `          <ram:CityName>Hamburg</ram:CityName>` && |\n|.
        result = result && `          <ram:CountryID>DE</ram:CountryID>` && |\n|.
        result = result && `        </ram:PostalTradeAddress>` && |\n|.
        result = result && `        <ram:URIUniversalCommunication>` && |\n|.
        result = result && `          <ram:URIID schemeID="EM">invoices@example.example</ram:URIID>` && |\n|.
        result = result && `        </ram:URIUniversalCommunication>` && |\n|.
        result = result && `      </ram:BuyerTradeParty>` && |\n|.
        result = result && `    </ram:ApplicableHeaderTradeAgreement>` && |\n|.
        result = result && `    <ram:ApplicableHeaderTradeDelivery>` && |\n|.
        result = result && `      <ram:ActualDeliverySupplyChainEvent>` && |\n|.
        result = result && `        <ram:OccurrenceDateTime>` && |\n|.
        result = result && `          <udt:DateTimeString format="102">20270110</udt:DateTimeString>` && |\n|.
        result = result && `        </ram:OccurrenceDateTime>` && |\n|.
        result = result && `      </ram:ActualDeliverySupplyChainEvent>` && |\n|.
        result = result && `    </ram:ApplicableHeaderTradeDelivery>` && |\n|.
        result = result && `    <ram:ApplicableHeaderTradeSettlement>` && |\n|.
        result = result && `      <ram:InvoiceCurrencyCode>EUR</ram:InvoiceCurrencyCode>` && |\n|.
        result = result && `      <ram:SpecifiedTradeSettlementPaymentMeans>` && |\n|.
        result = result && `        <ram:TypeCode>58</ram:TypeCode>` && |\n|.
        result = result && `        <ram:PayeePartyCreditorFinancialAccount>` && |\n|.
        result = result && `          <ram:IBANID>DE91100000000123456789</ram:IBANID>` && |\n|.
        result = result && `        </ram:PayeePartyCreditorFinancialAccount>` && |\n|.
        result = result && `      </ram:SpecifiedTradeSettlementPaymentMeans>` && |\n|.
        result = result && `      <ram:ApplicableTradeTax>` && |\n|.
        result = result && `        <ram:CalculatedAmount>228.00</ram:CalculatedAmount>` && |\n|.
        result = result && `        <ram:TypeCode>VAT</ram:TypeCode>` && |\n|.
        result = result && `        <ram:BasisAmount>1200.00</ram:BasisAmount>` && |\n|.
        result = result && `        <ram:CategoryCode>S</ram:CategoryCode>` && |\n|.
        result = result && `        <ram:RateApplicablePercent>19</ram:RateApplicablePercent>` && |\n|.
        result = result && `      </ram:ApplicableTradeTax>` && |\n|.
        result = result && `      <ram:SpecifiedTradePaymentTerms>` && |\n|.
        result = result && `        <ram:Description>Payable within 30 days net</ram:Description>` && |\n|.
        result = result && `        <ram:DueDateDateTime>` && |\n|.
        result = result && `          <udt:DateTimeString format="102">20270214</udt:DateTimeString>` && |\n|.
        result = result && `        </ram:DueDateDateTime>` && |\n|.
        result = result && `      </ram:SpecifiedTradePaymentTerms>` && |\n|.
        result = result && `      <ram:SpecifiedTradeSettlementHeaderMonetarySummation>` && |\n|.
        result = result && `        <ram:LineTotalAmount>1200.00</ram:LineTotalAmount>` && |\n|.
        result = result && `        <ram:TaxBasisTotalAmount>1200.00</ram:TaxBasisTotalAmount>` && |\n|.
        result = result && `        <ram:TaxTotalAmount currencyID="EUR">228.00</ram:TaxTotalAmount>` && |\n|.
        result = result && `        <ram:GrandTotalAmount>1428.00</ram:GrandTotalAmount>` && |\n|.
        result = result && `        <ram:DuePayableAmount>1428.00</ram:DuePayableAmount>` && |\n|.
        result = result && `      </ram:SpecifiedTradeSettlementHeaderMonetarySummation>` && |\n|.
        result = result && `    </ram:ApplicableHeaderTradeSettlement>` && |\n|.
        result = result && `  </rsm:SupplyChainTradeTransaction>` && |\n|.
        result = result && `</rsm:CrossIndustryInvoice>` && |\n|.
      WHEN `vat-rates`.
        result = `<?xml version="1.0" encoding="UTF-8"?>` && |\n|.
        result = result && `<rsm:CrossIndustryInvoice xmlns:rsm="urn:un:unece:uncefact:data:standard:CrossIndustryInvoice:100" xmlns:ram="urn:un:une`.
        result = result && `ce:uncefact:data:standard:ReusableAggregateBusinessInformationEntity:100" xmlns:qdt="urn:un:unece:uncefact:data:standard`.
        result = result && `:QualifiedDataType:100" xmlns:udt="urn:un:unece:uncefact:data:standard:UnqualifiedDataType:100">` && |\n|.
        result = result && `  <rsm:ExchangedDocumentContext>` && |\n|.
        result = result && `    <ram:BusinessProcessSpecifiedDocumentContextParameter>` && |\n|.
        result = result && `      <ram:ID>urn:fdc:peppol.eu:2017:poacc:billing:01:1.0</ram:ID>` && |\n|.
        result = result && `    </ram:BusinessProcessSpecifiedDocumentContextParameter>` && |\n|.
        result = result && `    <ram:GuidelineSpecifiedDocumentContextParameter>` && |\n|.
        result = result && `      <ram:ID>urn:cen.eu:en16931:2017#compliant#urn:xeinkauf.de:kosit:xrechnung_3.0</ram:ID>` && |\n|.
        result = result && `    </ram:GuidelineSpecifiedDocumentContextParameter>` && |\n|.
        result = result && `  </rsm:ExchangedDocumentContext>` && |\n|.
        result = result && `  <rsm:ExchangedDocument>` && |\n|.
        result = result && `    <ram:ID>RE-2027-0003</ram:ID>` && |\n|.
        result = result && `    <ram:TypeCode>380</ram:TypeCode>` && |\n|.
        result = result && `    <ram:IssueDateTime>` && |\n|.
        result = result && `      <udt:DateTimeString format="102">20270115</udt:DateTimeString>` && |\n|.
        result = result && `    </ram:IssueDateTime>` && |\n|.
        result = result && `  </rsm:ExchangedDocument>` && |\n|.
        result = result && `  <rsm:SupplyChainTradeTransaction>` && |\n|.
        result = result && `    <ram:IncludedSupplyChainTradeLineItem>` && |\n|.
        result = result && `      <ram:AssociatedDocumentLineDocument>` && |\n|.
        result = result && `        <ram:LineID>1</ram:LineID>` && |\n|.
        result = result && `      </ram:AssociatedDocumentLineDocument>` && |\n|.
        result = result && `      <ram:SpecifiedTradeProduct>` && |\n|.
        result = result && `        <ram:Name>Pump</ram:Name>` && |\n|.
        result = result && `      </ram:SpecifiedTradeProduct>` && |\n|.
        result = result && `      <ram:SpecifiedLineTradeAgreement>` && |\n|.
        result = result && `        <ram:NetPriceProductTradePrice>` && |\n|.
        result = result && `          <ram:ChargeAmount>100</ram:ChargeAmount>` && |\n|.
        result = result && `        </ram:NetPriceProductTradePrice>` && |\n|.
        result = result && `      </ram:SpecifiedLineTradeAgreement>` && |\n|.
        result = result && `      <ram:SpecifiedLineTradeDelivery>` && |\n|.
        result = result && `        <ram:BilledQuantity unitCode="C62">1</ram:BilledQuantity>` && |\n|.
        result = result && `      </ram:SpecifiedLineTradeDelivery>` && |\n|.
        result = result && `      <ram:SpecifiedLineTradeSettlement>` && |\n|.
        result = result && `        <ram:ApplicableTradeTax>` && |\n|.
        result = result && `          <ram:TypeCode>VAT</ram:TypeCode>` && |\n|.
        result = result && `          <ram:CategoryCode>S</ram:CategoryCode>` && |\n|.
        result = result && `          <ram:RateApplicablePercent>19</ram:RateApplicablePercent>` && |\n|.
        result = result && `        </ram:ApplicableTradeTax>` && |\n|.
        result = result && `        <ram:SpecifiedTradeSettlementLineMonetarySummation>` && |\n|.
        result = result && `          <ram:LineTotalAmount>100.00</ram:LineTotalAmount>` && |\n|.
        result = result && `        </ram:SpecifiedTradeSettlementLineMonetarySummation>` && |\n|.
        result = result && `      </ram:SpecifiedLineTradeSettlement>` && |\n|.
        result = result && `    </ram:IncludedSupplyChainTradeLineItem>` && |\n|.
        result = result && `    <ram:IncludedSupplyChainTradeLineItem>` && |\n|.
        result = result && `      <ram:AssociatedDocumentLineDocument>` && |\n|.
        result = result && `        <ram:LineID>2</ram:LineID>` && |\n|.
        result = result && `      </ram:AssociatedDocumentLineDocument>` && |\n|.
        result = result && `      <ram:SpecifiedTradeProduct>` && |\n|.
        result = result && `        <ram:Name>Manual</ram:Name>` && |\n|.
        result = result && `      </ram:SpecifiedTradeProduct>` && |\n|.
        result = result && `      <ram:SpecifiedLineTradeAgreement>` && |\n|.
        result = result && `        <ram:NetPriceProductTradePrice>` && |\n|.
        result = result && `          <ram:ChargeAmount>20</ram:ChargeAmount>` && |\n|.
        result = result && `        </ram:NetPriceProductTradePrice>` && |\n|.
        result = result && `      </ram:SpecifiedLineTradeAgreement>` && |\n|.
        result = result && `      <ram:SpecifiedLineTradeDelivery>` && |\n|.
        result = result && `        <ram:BilledQuantity unitCode="C62">3</ram:BilledQuantity>` && |\n|.
        result = result && `      </ram:SpecifiedLineTradeDelivery>` && |\n|.
        result = result && `      <ram:SpecifiedLineTradeSettlement>` && |\n|.
        result = result && `        <ram:ApplicableTradeTax>` && |\n|.
        result = result && `          <ram:TypeCode>VAT</ram:TypeCode>` && |\n|.
        result = result && `          <ram:CategoryCode>S</ram:CategoryCode>` && |\n|.
        result = result && `          <ram:RateApplicablePercent>7</ram:RateApplicablePercent>` && |\n|.
        result = result && `        </ram:ApplicableTradeTax>` && |\n|.
        result = result && `        <ram:SpecifiedTradeSettlementLineMonetarySummation>` && |\n|.
        result = result && `          <ram:LineTotalAmount>60.00</ram:LineTotalAmount>` && |\n|.
        result = result && `        </ram:SpecifiedTradeSettlementLineMonetarySummation>` && |\n|.
        result = result && `      </ram:SpecifiedLineTradeSettlement>` && |\n|.
        result = result && `    </ram:IncludedSupplyChainTradeLineItem>` && |\n|.
        result = result && `    <ram:IncludedSupplyChainTradeLineItem>` && |\n|.
        result = result && `      <ram:AssociatedDocumentLineDocument>` && |\n|.
        result = result && `        <ram:LineID>3</ram:LineID>` && |\n|.
        result = result && `      </ram:AssociatedDocumentLineDocument>` && |\n|.
        result = result && `      <ram:SpecifiedTradeProduct>` && |\n|.
        result = result && `        <ram:Name>Training</ram:Name>` && |\n|.
        result = result && `      </ram:SpecifiedTradeProduct>` && |\n|.
        result = result && `      <ram:SpecifiedLineTradeAgreement>` && |\n|.
        result = result && `        <ram:NetPriceProductTradePrice>` && |\n|.
        result = result && `          <ram:ChargeAmount>50</ram:ChargeAmount>` && |\n|.
        result = result && `        </ram:NetPriceProductTradePrice>` && |\n|.
        result = result && `      </ram:SpecifiedLineTradeAgreement>` && |\n|.
        result = result && `      <ram:SpecifiedLineTradeDelivery>` && |\n|.
        result = result && `        <ram:BilledQuantity unitCode="C62">1</ram:BilledQuantity>` && |\n|.
        result = result && `      </ram:SpecifiedLineTradeDelivery>` && |\n|.
        result = result && `      <ram:SpecifiedLineTradeSettlement>` && |\n|.
        result = result && `        <ram:ApplicableTradeTax>` && |\n|.
        result = result && `          <ram:TypeCode>VAT</ram:TypeCode>` && |\n|.
        result = result && `          <ram:CategoryCode>E</ram:CategoryCode>` && |\n|.
        result = result && `          <ram:RateApplicablePercent>0</ram:RateApplicablePercent>` && |\n|.
        result = result && `        </ram:ApplicableTradeTax>` && |\n|.
        result = result && `        <ram:SpecifiedTradeSettlementLineMonetarySummation>` && |\n|.
        result = result && `          <ram:LineTotalAmount>50.00</ram:LineTotalAmount>` && |\n|.
        result = result && `        </ram:SpecifiedTradeSettlementLineMonetarySummation>` && |\n|.
        result = result && `      </ram:SpecifiedLineTradeSettlement>` && |\n|.
        result = result && `    </ram:IncludedSupplyChainTradeLineItem>` && |\n|.
        result = result && `    <ram:ApplicableHeaderTradeAgreement>` && |\n|.
        result = result && `      <ram:BuyerReference>04011000-12345-34</ram:BuyerReference>` && |\n|.
        result = result && `      <ram:SellerTradeParty>` && |\n|.
        result = result && `        <ram:Name>ACME GmbH</ram:Name>` && |\n|.
        result = result && `        <ram:DefinedTradeContact>` && |\n|.
        result = result && `          <ram:PersonName>Accounts receivable</ram:PersonName>` && |\n|.
        result = result && `          <ram:TelephoneUniversalCommunication>` && |\n|.
        result = result && `            <ram:CompleteNumber>+49 30 1234567</ram:CompleteNumber>` && |\n|.
        result = result && `          </ram:TelephoneUniversalCommunication>` && |\n|.
        result = result && `          <ram:EmailURIUniversalCommunication>` && |\n|.
        result = result && `            <ram:URIID>ar@acme.example</ram:URIID>` && |\n|.
        result = result && `          </ram:EmailURIUniversalCommunication>` && |\n|.
        result = result && `        </ram:DefinedTradeContact>` && |\n|.
        result = result && `        <ram:PostalTradeAddress>` && |\n|.
        result = result && `          <ram:PostcodeCode>10115</ram:PostcodeCode>` && |\n|.
        result = result && `          <ram:LineOne>Example Street 1</ram:LineOne>` && |\n|.
        result = result && `          <ram:CityName>Berlin</ram:CityName>` && |\n|.
        result = result && `          <ram:CountryID>DE</ram:CountryID>` && |\n|.
        result = result && `        </ram:PostalTradeAddress>` && |\n|.
        result = result && `        <ram:URIUniversalCommunication>` && |\n|.
        result = result && `          <ram:URIID schemeID="EM">invoice@acme.example</ram:URIID>` && |\n|.
        result = result && `        </ram:URIUniversalCommunication>` && |\n|.
        result = result && `        <ram:SpecifiedTaxRegistration>` && |\n|.
        result = result && `          <ram:ID schemeID="VA">DE123456789</ram:ID>` && |\n|.
        result = result && `        </ram:SpecifiedTaxRegistration>` && |\n|.
        result = result && `      </ram:SellerTradeParty>` && |\n|.
        result = result && `      <ram:BuyerTradeParty>` && |\n|.
        result = result && `        <ram:Name>Example AG</ram:Name>` && |\n|.
        result = result && `        <ram:PostalTradeAddress>` && |\n|.
        result = result && `          <ram:PostcodeCode>20095</ram:PostcodeCode>` && |\n|.
        result = result && `          <ram:LineOne>Sample Road 2</ram:LineOne>` && |\n|.
        result = result && `          <ram:CityName>Hamburg</ram:CityName>` && |\n|.
        result = result && `          <ram:CountryID>DE</ram:CountryID>` && |\n|.
        result = result && `        </ram:PostalTradeAddress>` && |\n|.
        result = result && `        <ram:URIUniversalCommunication>` && |\n|.
        result = result && `          <ram:URIID schemeID="EM">invoices@example.example</ram:URIID>` && |\n|.
        result = result && `        </ram:URIUniversalCommunication>` && |\n|.
        result = result && `      </ram:BuyerTradeParty>` && |\n|.
        result = result && `    </ram:ApplicableHeaderTradeAgreement>` && |\n|.
        result = result && `    <ram:ApplicableHeaderTradeDelivery>` && |\n|.
        result = result && `      <ram:ActualDeliverySupplyChainEvent>` && |\n|.
        result = result && `        <ram:OccurrenceDateTime>` && |\n|.
        result = result && `          <udt:DateTimeString format="102">20270110</udt:DateTimeString>` && |\n|.
        result = result && `        </ram:OccurrenceDateTime>` && |\n|.
        result = result && `      </ram:ActualDeliverySupplyChainEvent>` && |\n|.
        result = result && `    </ram:ApplicableHeaderTradeDelivery>` && |\n|.
        result = result && `    <ram:ApplicableHeaderTradeSettlement>` && |\n|.
        result = result && `      <ram:InvoiceCurrencyCode>EUR</ram:InvoiceCurrencyCode>` && |\n|.
        result = result && `      <ram:SpecifiedTradeSettlementPaymentMeans>` && |\n|.
        result = result && `        <ram:TypeCode>58</ram:TypeCode>` && |\n|.
        result = result && `        <ram:PayeePartyCreditorFinancialAccount>` && |\n|.
        result = result && `          <ram:IBANID>DE91100000000123456789</ram:IBANID>` && |\n|.
        result = result && `        </ram:PayeePartyCreditorFinancialAccount>` && |\n|.
        result = result && `      </ram:SpecifiedTradeSettlementPaymentMeans>` && |\n|.
        result = result && `      <ram:ApplicableTradeTax>` && |\n|.
        result = result && `        <ram:CalculatedAmount>19.00</ram:CalculatedAmount>` && |\n|.
        result = result && `        <ram:TypeCode>VAT</ram:TypeCode>` && |\n|.
        result = result && `        <ram:BasisAmount>100.00</ram:BasisAmount>` && |\n|.
        result = result && `        <ram:CategoryCode>S</ram:CategoryCode>` && |\n|.
        result = result && `        <ram:RateApplicablePercent>19</ram:RateApplicablePercent>` && |\n|.
        result = result && `      </ram:ApplicableTradeTax>` && |\n|.
        result = result && `      <ram:ApplicableTradeTax>` && |\n|.
        result = result && `        <ram:CalculatedAmount>4.20</ram:CalculatedAmount>` && |\n|.
        result = result && `        <ram:TypeCode>VAT</ram:TypeCode>` && |\n|.
        result = result && `        <ram:BasisAmount>60.00</ram:BasisAmount>` && |\n|.
        result = result && `        <ram:CategoryCode>S</ram:CategoryCode>` && |\n|.
        result = result && `        <ram:RateApplicablePercent>7</ram:RateApplicablePercent>` && |\n|.
        result = result && `      </ram:ApplicableTradeTax>` && |\n|.
        result = result && `      <ram:ApplicableTradeTax>` && |\n|.
        result = result && `        <ram:CalculatedAmount>0.00</ram:CalculatedAmount>` && |\n|.
        result = result && `        <ram:TypeCode>VAT</ram:TypeCode>` && |\n|.
        result = result && `        <ram:ExemptionReason>Exempt training service</ram:ExemptionReason>` && |\n|.
        result = result && `        <ram:BasisAmount>50.00</ram:BasisAmount>` && |\n|.
        result = result && `        <ram:CategoryCode>E</ram:CategoryCode>` && |\n|.
        result = result && `        <ram:RateApplicablePercent>0</ram:RateApplicablePercent>` && |\n|.
        result = result && `      </ram:ApplicableTradeTax>` && |\n|.
        result = result && `      <ram:SpecifiedTradePaymentTerms>` && |\n|.
        result = result && `        <ram:Description>Payable within 30 days net</ram:Description>` && |\n|.
        result = result && `        <ram:DueDateDateTime>` && |\n|.
        result = result && `          <udt:DateTimeString format="102">20270214</udt:DateTimeString>` && |\n|.
        result = result && `        </ram:DueDateDateTime>` && |\n|.
        result = result && `      </ram:SpecifiedTradePaymentTerms>` && |\n|.
        result = result && `      <ram:SpecifiedTradeSettlementHeaderMonetarySummation>` && |\n|.
        result = result && `        <ram:LineTotalAmount>210.00</ram:LineTotalAmount>` && |\n|.
        result = result && `        <ram:TaxBasisTotalAmount>210.00</ram:TaxBasisTotalAmount>` && |\n|.
        result = result && `        <ram:TaxTotalAmount currencyID="EUR">23.20</ram:TaxTotalAmount>` && |\n|.
        result = result && `        <ram:GrandTotalAmount>233.20</ram:GrandTotalAmount>` && |\n|.
        result = result && `        <ram:TotalPrepaidAmount>50.00</ram:TotalPrepaidAmount>` && |\n|.
        result = result && `        <ram:DuePayableAmount>183.20</ram:DuePayableAmount>` && |\n|.
        result = result && `      </ram:SpecifiedTradeSettlementHeaderMonetarySummation>` && |\n|.
        result = result && `    </ram:ApplicableHeaderTradeSettlement>` && |\n|.
        result = result && `  </rsm:SupplyChainTradeTransaction>` && |\n|.
        result = result && `</rsm:CrossIndustryInvoice>` && |\n|.
    ENDCASE.
    " END GENERATED

  ENDMETHOD.

ENDCLASS.


CLASS ltcl_cii DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS write_minimal            FOR TESTING.
    METHODS write_allowances_charges FOR TESTING.
    METHODS write_vat_rates          FOR TESTING.
    METHODS write_credit_note        FOR TESTING.
    METHODS write_en16931            FOR TESTING.
    METHODS write_escapes_text       FOR TESTING.
    METHODS write_not_subject_rate   FOR TESTING.
    METHODS write_one_tax_point_date FOR TESTING.
    METHODS write_role_fields_only FOR TESTING.
    METHODS write_unknown_profile    FOR TESTING.
    METHODS write_unknown_type_code  FOR TESTING.
    METHODS guideline_id             FOR TESTING.
    METHODS write_zugferd_subsets    FOR TESTING.
    METHODS left_out                 FOR TESTING.
    METHODS several_preceding        FOR TESTING.
    METHODS trading_name_minimum     FOR TESTING.
    METHODS read_expected_file       FOR TESTING.
    METHODS read_other_prefixes      FOR TESTING.
    METHODS read_skips_unknown       FOR TESTING.
    METHODS read_department          FOR TESTING.
    METHODS read_not_a_number        FOR TESTING.
    METHODS read_not_a_date FOR TESTING.
    METHODS read_values_on_own_lines FOR TESTING.
    METHODS read_blank_value         FOR TESTING.
    METHODS read_wrong_root          FOR TESTING.
    METHODS read_not_well_formed     FOR TESTING.
    METHODS round_trip_samples       FOR TESTING.
    METHODS samples_both_syntaxes    FOR TESTING.

    "! The bytes of a text
    CLASS-METHODS bytes
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE xstring.

    "! The XML of a sample as text
    CLASS-METHODS xml
      IMPORTING
        invoice       TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice
        profile       TYPE string DEFAULT zabapdoc_cl_adoc_einv=>profiles-xrechnung
      RETURNING
        VALUE(result) TYPE string.

    "! The sample, written, against its expected file
    CLASS-METHODS assert_sample
      IMPORTING
        name TYPE string.

ENDCLASS.


CLASS ltcl_cii IMPLEMENTATION.

  METHOD xml.

    result = zabapdoc_cl_adoc_einv_context=>conv_get_string_by_xstring(
                 zabapdoc_cl_adoc_einv_cii=>write( invoice = invoice
                                                   profile = profile ) ).

  ENDMETHOD.

  METHOD assert_sample.

    DATA lt_sample TYPE ltcl_samples=>ty_t_sample.
    DATA ls_sample LIKE LINE OF lt_sample.
    FIELD-SYMBOLS <temp24> LIKE LINE OF lt_sample.
    DATA temp25 LIKE sy-tabix.
    lt_sample = ltcl_samples=>samples( ).
    temp25 = sy-tabix.
    READ TABLE lt_sample WITH KEY name = name ASSIGNING <temp24>.
    sy-tabix = temp25.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_sample = <temp24>.
    cl_abap_unit_assert=>assert_equals( exp = ltcl_samples=>expected( name )
                                        act = xml( invoice = ls_sample-invoice
                                                   profile = ls_sample-profile )
                                        msg = |test/cii/{ name }.xml| ).

  ENDMETHOD.

  METHOD write_minimal.

    assert_sample( `minimal` ).

  ENDMETHOD.

  METHOD write_allowances_charges.

    assert_sample( `allowances-charges` ).

  ENDMETHOD.

  METHOD write_vat_rates.

    assert_sample( `vat-rates` ).

  ENDMETHOD.

  METHOD write_credit_note.

    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    ls_invoice = ltcl_samples=>minimal( ).
    ls_invoice-type_code = zabapdoc_cl_adoc_einv=>type_codes-credit_note.

    cl_abap_unit_assert=>assert_char_cp( exp = `*<ram:TypeCode>381</ram:TypeCode>*`
                                         act = xml( ls_invoice ) ).

  ENDMETHOD.

  METHOD write_en16931.

    DATA lv_xml TYPE string.
    lv_xml = xml( invoice = ltcl_samples=>minimal( )
                        profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ).

    cl_abap_unit_assert=>assert_char_cp( exp = `*<ram:ID>urn:cen.eu:en16931:2017</ram:ID>*`
                                         act = lv_xml ).

  ENDMETHOD.

  METHOD write_escapes_text.

    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    ls_invoice = ltcl_samples=>minimal( ).
    ls_invoice-seller-name = `Smith & Sons <Ltd>`.

    cl_abap_unit_assert=>assert_char_cp( exp = `*<ram:Name>Smith &amp; Sons &lt;Ltd&gt;</ram:Name>*`
                                         act = xml( ls_invoice ) ).

  ENDMETHOD.

  METHOD write_not_subject_rate.

    " BR-DE-14: the VAT category rate (BT-119) of a VAT breakdown must be there, also for
    " the category O (not subject to VAT) - the XRechnung test suite writes 0
    " (01.04a-INVOICE_uncefact.xml). BR-O-05: the line (BT-152) has no rate
    DATA lv_xml TYPE string.
    lv_xml = xml( ltcl_samples=>not_subject( ) ).

    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = count( val = lv_xml sub = `<ram:RateApplicablePercent>0</ram:RateApplicablePercent>` ) ).
    cl_abap_unit_assert=>assert_char_cp(
        exp = `*<ram:BasisAmount>1200.00</ram:BasisAmount>*<ram:CategoryCode>O</ram:CategoryCode>*<ram:RateApplicablePercent>*`
        act = lv_xml ).

  ENDMETHOD.

  METHOD write_one_tax_point_date.

    " CII-SR-461: only one TaxPointDate shall be present - the tax point date (BT-7) stands
    " in the first VAT breakdown only, as in the XRechnung test suite (02.01a-INVOICE_uncefact.xml)
    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA lv_xml TYPE string.
    ls_invoice = ltcl_samples=>vat_rates( ).
    ls_invoice-tax_point_date = `20270131`.

    lv_xml = xml( ls_invoice ).

    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = count( val = lv_xml sub = `<ram:BasisAmount>` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = count( val = lv_xml sub = `<ram:TaxPointDate>` ) ).
    " and it is read again
    cl_abap_unit_assert=>assert_equals(
        exp = ls_invoice-tax_point_date
        act = zabapdoc_cl_adoc_einv_cii=>read( zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( lv_xml ) )-tax_point_date ).

  ENDMETHOD.

  METHOD write_role_fields_only.

    " a payee has identifiers, a name and a legal registration (BG-10), a tax representative
    " a name, an address and a VAT identifier (BG-11), a buyer no additional legal
    " information (BT-33) - what else is filled has no business term and is not written
    DATA temp42 TYPE zabapdoc_cl_adoc_einv=>ty_s_party.
    DATA temp26 TYPE zabapdoc_cl_adoc_einv=>ty_t_id.
    DATA temp27 LIKE LINE OF temp26.
    DATA ls_party LIKE temp42.
    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA lv_xml TYPE string.
    DATA temp1 TYPE xsdboolean.
    DATA ls_read TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA temp43 TYPE zabapdoc_cl_adoc_einv=>ty_s_party.
    DATA temp44 TYPE zabapdoc_cl_adoc_einv=>ty_s_party.
    CLEAR temp42.
    temp42-name = `Example Factoring GmbH`.
    temp42-trading_name = `not in the role`.
    CLEAR temp26.
    temp27-id = `P-1`.
    INSERT temp27 INTO TABLE temp26.
    temp42-t_id = temp26.
    CLEAR temp42-legal_id.
    temp42-legal_id-id = `HRB 1`.
    temp42-vat_id = `DE111111111`.
    temp42-tax_id = `not in the role`.
    temp42-legal_info = `not in the role`.
    CLEAR temp42-electronic_address.
    temp42-electronic_address-id = `payee@acme.example`.
    temp42-electronic_address-scheme = `EM`.
    CLEAR temp42-address.
    temp42-address-city = `Berlin`.
    temp42-address-country = `DE`.
    CLEAR temp42-contact.
    temp42-contact-name = `not in the role`.
    ls_party = temp42.
    ls_invoice = ltcl_samples=>minimal( ).
    ls_invoice-payee = ls_party.
    ls_invoice-tax_representative = ls_party.
    ls_invoice-buyer-legal_info = `not in the role`.

    lv_xml = xml( ls_invoice ).

    temp1 = boolc( lv_xml CS `not in the role` ).
    cl_abap_unit_assert=>assert_false( temp1 ).
    ls_read = zabapdoc_cl_adoc_einv_cii=>read( bytes( lv_xml ) ).
    CLEAR temp43.
    temp43-name = ls_party-name.
    temp43-t_id = ls_party-t_id.
    temp43-legal_id = ls_party-legal_id.
    cl_abap_unit_assert=>assert_equals( exp = temp43
                                        act = ls_read-payee ).
    CLEAR temp44.
    temp44-name = ls_party-name.
    temp44-vat_id = ls_party-vat_id.
    temp44-address = ls_party-address.
    cl_abap_unit_assert=>assert_equals( exp = temp44
                                        act = ls_read-tax_representative ).

    " EXTENDED has a place for all of them
    ls_read = zabapdoc_cl_adoc_einv_cii=>read( bytes( xml( invoice = ls_invoice
                                                           profile = zabapdoc_cl_adoc_einv=>profiles-extended ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = ls_party-address
                                        act = ls_read-payee-address ).
    cl_abap_unit_assert=>assert_equals( exp = ls_party-contact
                                        act = ls_read-tax_representative-contact ).

  ENDMETHOD.

  METHOD write_unknown_profile.

    TRY.
        zabapdoc_cl_adoc_einv_cii=>write( invoice = ltcl_samples=>minimal( )
                                          profile = `NO PROFILE` ).
        cl_abap_unit_assert=>fail( `an unknown profile raises` ).
      CATCH zabapdoc_cx_adoc_einv_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD write_unknown_type_code.

    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    ls_invoice = ltcl_samples=>minimal( ).
    ls_invoice-type_code = `326`.

    TRY.
        zabapdoc_cl_adoc_einv_cii=>write( invoice = ls_invoice
                                          profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung ).
        cl_abap_unit_assert=>fail( `a document type other than 380 and 381 raises` ).
      CATCH zabapdoc_cx_adoc_einv_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD guideline_id.

    cl_abap_unit_assert=>assert_equals(
        exp = `urn:cen.eu:en16931:2017#compliant#urn:xeinkauf.de:kosit:xrechnung_3.0`
        act = zabapdoc_cl_adoc_einv_cii=>guideline_id( zabapdoc_cl_adoc_einv=>profiles-xrechnung ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `urn:cen.eu:en16931:2017`
        act = zabapdoc_cl_adoc_einv_cii=>guideline_id( `en 16931` ) ).

  ENDMETHOD.

  METHOD write_zugferd_subsets.

    DATA temp45 TYPE ltcl_samples=>ty_t_sample.
    DATA ls_sample LIKE LINE OF temp45.
      DATA lv_xml TYPE string.
      DATA ls_read TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
      DATA temp2 TYPE xsdboolean.
      DATA temp1 TYPE xsdboolean.
    temp45 = ltcl_samples=>zugferd( ).
    LOOP AT temp45 INTO ls_sample.
      lv_xml = xml( invoice = ls_sample-invoice
                          profile = ls_sample-profile ).
      ls_read = zabapdoc_cl_adoc_einv_cii=>read( bytes( lv_xml ) ).
      cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_einv_cii=>guideline_id( ls_sample-profile )
                                          act = ls_read-specification_id
                                          msg = ls_sample-name ).
      " what every profile carries: the number, the seller, the totals
      cl_abap_unit_assert=>assert_equals( exp = ls_sample-invoice-number
                                          act = ls_read-number ).
      cl_abap_unit_assert=>assert_equals( exp = ls_sample-invoice-seller-name
                                          act = ls_read-seller-name ).
      cl_abap_unit_assert=>assert_equals( exp = ls_sample-invoice-totals-due
                                          act = ls_read-totals-due ).
      " lines in BASIC and EXTENDED only
      temp2 = boolc( ls_sample-profile = zabapdoc_cl_adoc_einv=>profiles-basic
OR ls_sample-profile = zabapdoc_cl_adoc_einv=>profiles-extended ).
      temp1 = boolc( ls_read-t_line IS NOT INITIAL ).
      cl_abap_unit_assert=>assert_equals( exp = temp2
                                          act = temp1
                                          msg = ls_sample-name ).
      " nothing written empty but the delivery of MINIMUM, which has no content
      cl_abap_unit_assert=>assert_char_np( act = lv_xml
                                           exp = `*<ram:SpecifiedTradeSettlementHeaderMonetarySummation/>*` ).
    ENDLOOP.

    cl_abap_unit_assert=>assert_char_cp( act = xml( invoice = ltcl_samples=>vat_rates( )
                                                    profile = zabapdoc_cl_adoc_einv=>profiles-minimum )
                                         exp = `*<ram:ApplicableHeaderTradeDelivery/>*` ).
    cl_abap_unit_assert=>assert_equals(
        exp = `urn:factur-x.eu:1p0:basicwl`
        act = zabapdoc_cl_adoc_einv_cii=>guideline_id( zabapdoc_cl_adoc_einv=>profiles-basic_wl ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `urn:cen.eu:en16931:2017#conformant#urn:factur-x.eu:1p0:extended`
        act = zabapdoc_cl_adoc_einv_cii=>guideline_id( `extended` ) ).

  ENDMETHOD.

  METHOD trading_name_minimum.

    " MINIMUM has no place for a trading name (BT-28, BT-45): without a registration number
    " (BT-30, BT-47) nothing of the legal organisation is left, and the profile rejects an
    " empty one
    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA lv_xml TYPE string.
    DATA temp3 TYPE xsdboolean.
    DATA lt_path TYPE string_table.
    DATA temp4 TYPE xsdboolean.
    DATA temp1 LIKE sy-subrc.
    ls_invoice = zabapdoc_cl_adoc_einv_demo=>invoice( ).
    CLEAR: ls_invoice-seller-legal_id, ls_invoice-buyer-legal_id.
    ls_invoice-seller-trading_name = `ACME`.
    ls_invoice-buyer-trading_name  = `Example`.
    lv_xml = zabapdoc_cl_adoc_einv_context=>conv_get_string_by_xstring(
      zabapdoc_cl_adoc_einv_cii=>write( invoice = ls_invoice
                                        profile = zabapdoc_cl_adoc_einv=>profiles-minimum ) ).
    temp3 = boolc( lv_xml CS `SpecifiedLegalOrganization` ).
    cl_abap_unit_assert=>assert_false( temp3 ).
    lt_path = zabapdoc_cl_adoc_einv_cii=>left_out( invoice = ls_invoice
                                                         profile = zabapdoc_cl_adoc_einv=>profiles-minimum ).
    READ TABLE lt_path WITH KEY table_line = `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty/SpecifiedLegalOrganization/TradingBusinessName` TRANSPORTING NO FIELDS.
    temp1 = sy-subrc.
    temp4 = boolc( temp1 = 0 ).
    cl_abap_unit_assert=>assert_true( temp4 ).

  ENDMETHOD.

  METHOD several_preceding.

    " BASIC WL, BASIC and EXTENDED hold any number of preceding invoices (BG-3), the CII of
    " EN 16931 and XRechnung one: the others are left out, and left_out( ) says so
    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA temp46 TYPE zabapdoc_cl_adoc_einv=>ty_t_preceding.
    DATA temp47 LIKE LINE OF temp46.
    DATA temp28 TYPE string_table.
    DATA temp48 LIKE temp28.
    DATA lv_profile LIKE LINE OF temp48.
      DATA lt_path TYPE string_table.
    DATA temp30 TYPE string_table.
    DATA temp49 LIKE temp30.
      DATA temp50 TYPE zabapdoc_cl_adoc_einv=>ty_t_preceding.
      DATA temp51 LIKE LINE OF temp50.
      DATA temp52 TYPE string_table.
      DATA temp54 TYPE zabapdoc_cl_adoc_einv=>ty_t_finding.
    ls_invoice = zabapdoc_cl_adoc_einv_demo=>invoice( ).
    ls_invoice-type_code = zabapdoc_cl_adoc_einv=>type_codes-credit_note.
    CLEAR temp46.
    CLEAR temp47.
    temp47-number = `RE-1`.
    temp47-issue_date = `20261201`.
    INSERT temp47 INTO TABLE temp46.
    CLEAR temp47.
    temp47-number = `RE-2`.
    INSERT temp47 INTO TABLE temp46.
    CLEAR temp47.
    temp47-number = `RE-3`.
    temp47-issue_date = `20261203`.
    INSERT temp47 INTO TABLE temp46.
    ls_invoice-t_preceding = temp46.
    CLEAR temp28.
    INSERT zabapdoc_cl_adoc_einv=>profiles-basic_wl INTO TABLE temp28.
    INSERT zabapdoc_cl_adoc_einv=>profiles-basic INTO TABLE temp28.
    INSERT zabapdoc_cl_adoc_einv=>profiles-extended INTO TABLE temp28.
    temp48 = temp28.
    LOOP AT temp48 INTO lv_profile.
      cl_abap_unit_assert=>assert_equals(
        act = zabapdoc_cl_adoc_einv_cii=>read( zabapdoc_cl_adoc_einv_cii=>write(
          invoice = ls_invoice
          profile = lv_profile ) )-t_preceding
        exp = ls_invoice-t_preceding
        msg = lv_profile ).
      lt_path = zabapdoc_cl_adoc_einv_cii=>left_out( invoice = ls_invoice
                                                           profile = lv_profile ).
      LOOP AT lt_path TRANSPORTING NO FIELDS WHERE table_line CS `InvoiceReferencedDocument`.
        cl_abap_unit_assert=>fail( lv_profile ).
      ENDLOOP.
    ENDLOOP.

    CLEAR temp30.
    INSERT zabapdoc_cl_adoc_einv=>profiles-en16931 INTO TABLE temp30.
    INSERT zabapdoc_cl_adoc_einv=>profiles-xrechnung INTO TABLE temp30.
    temp49 = temp30.
    LOOP AT temp49 INTO lv_profile.
      CLEAR temp50.
      temp51-number = `RE-1`.
      temp51-issue_date = `20261201`.
      INSERT temp51 INTO TABLE temp50.
      cl_abap_unit_assert=>assert_equals(
        act = zabapdoc_cl_adoc_einv_cii=>read( zabapdoc_cl_adoc_einv_cii=>write(
          invoice = ls_invoice
          profile = lv_profile ) )-t_preceding
        exp = temp50
        msg = lv_profile ).
      CLEAR temp52.
      INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/InvoiceReferencedDocument[2]` INTO TABLE temp52.
      INSERT `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/InvoiceReferencedDocument[3]` INTO TABLE temp52.
      cl_abap_unit_assert=>assert_equals(
        act = zabapdoc_cl_adoc_einv_cii=>left_out( invoice = ls_invoice
                                                   profile = lv_profile )
        exp = temp52
        msg = lv_profile ).
      " UBL holds all of them in these two profiles: no finding, whatever the syntax will be
      temp54 = zabapdoc_cl_adoc_einv=>validate_invoice( invoice = ls_invoice profile = lv_profile ).
      LOOP AT temp54
           TRANSPORTING NO FIELDS WHERE rule = `NOT-IN-PROFILE`.
        cl_abap_unit_assert=>fail( lv_profile ).
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

  METHOD left_out.

    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA lt_path TYPE string_table.
    DATA temp55 TYPE i.
    DATA n TYPE i.
    DATA lv_path LIKE LINE OF lt_path.
    DATA temp5 TYPE xsdboolean.
    DATA temp2 LIKE sy-subrc.
    DATA temp6 TYPE xsdboolean.
    DATA temp3 LIKE sy-subrc.
    ls_invoice = ltcl_samples=>vat_rates( ).

    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv_cii=>left_out(
                                             invoice = ls_invoice
                                             profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ) ).
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv_cii=>left_out(
                                             invoice = ls_invoice
                                             profile = zabapdoc_cl_adoc_einv=>profiles-extended ) ).
    lt_path = zabapdoc_cl_adoc_einv_cii=>left_out( invoice = ls_invoice
                                                         profile = zabapdoc_cl_adoc_einv=>profiles-minimum ).
    " each path once, an element with its content as one
    n = 0.
    LOOP AT lt_path INTO lv_path WHERE table_line = `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem`.
      n = n + 1.
    ENDLOOP.
    temp55 = n.
    cl_abap_unit_assert=>assert_equals(
        exp = 1
        act = temp55 ).
    READ TABLE lt_path WITH KEY table_line = `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/AssociatedDocumentLineDocument` TRANSPORTING NO FIELDS.
    temp2 = sy-subrc.
    temp5 = boolc( temp2 = 0 ).
    cl_abap_unit_assert=>assert_false( temp5 ).
    " the buyer's address: in the schema of MINIMUM, but not used
    READ TABLE lt_path WITH KEY table_line = `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty/PostalTradeAddress` TRANSPORTING NO FIELDS.
    temp3 = sy-subrc.
    temp6 = boolc( temp3 = 0 ).
    cl_abap_unit_assert=>assert_true( temp6 ).

  ENDMETHOD.

  METHOD bytes.

    result = zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( val ).

  ENDMETHOD.

  METHOD read_expected_file.

    " the file the writer wrote: the invoice, with BT-23 and BT-24 the profile added
    DATA ls_expected TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    ls_expected = ltcl_samples=>allowances_charges( ).
    ls_expected-business_process = zabapdoc_cl_adoc_einv_cii=>business_process_xrechnung.
    ls_expected-specification_id = zabapdoc_cl_adoc_einv_cii=>guideline-xrechnung.

    cl_abap_unit_assert=>assert_equals(
        exp = ls_expected
        act = zabapdoc_cl_adoc_einv_cii=>read( bytes( ltcl_samples=>expected( `allowances-charges` ) ) ) ).
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv_cii=>skipped( ) ).

  ENDMETHOD.

  METHOD read_other_prefixes.

    DATA lv_xml TYPE string.
    lv_xml = ltcl_samples=>expected( `minimal` ).
    " rsm as default namespace, ram as x, udt as d
    lv_xml = replace( val = lv_xml sub = `xmlns:rsm=` with = `xmlns=` occ = 0 ).
    lv_xml = replace( val = lv_xml sub = `rsm:` with = `` occ = 0 ).
    lv_xml = replace( val = lv_xml sub = `xmlns:ram=` with = `xmlns:x=` occ = 0 ).
    lv_xml = replace( val = lv_xml sub = `ram:` with = `x:` occ = 0 ).
    lv_xml = replace( val = lv_xml sub = `xmlns:udt=` with = `xmlns:d=` occ = 0 ).
    lv_xml = replace( val = lv_xml sub = `udt:` with = `d:` occ = 0 ).

    cl_abap_unit_assert=>assert_equals(
        exp = zabapdoc_cl_adoc_einv_cii=>read( bytes( ltcl_samples=>expected( `minimal` ) ) )
        act = zabapdoc_cl_adoc_einv_cii=>read( bytes( lv_xml ) ) ).

  ENDMETHOD.

  METHOD read_skips_unknown.

    DATA lv_xml TYPE string.
    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA temp56 TYPE string_table.
    lv_xml = replace( val  = ltcl_samples=>expected( `minimal` )
                            sub  = `<ram:TypeCode>380</ram:TypeCode>`
                            with = `<ram:TypeCode>380</ram:TypeCode><ram:Purpose>Test<ram:Inner>x</ram:Inner></ram:Purpose>` ).

    ls_invoice = zabapdoc_cl_adoc_einv_cii=>read( bytes( lv_xml ) ).

    " the element and everything inside it is left out, the rest is read
    CLEAR temp56.
    INSERT `/CrossIndustryInvoice/ExchangedDocument/Purpose` INTO TABLE temp56.
    cl_abap_unit_assert=>assert_equals( exp = temp56
                                        act = zabapdoc_cl_adoc_einv_cii=>skipped( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `380`
                                        act = ls_invoice-type_code ).
    cl_abap_unit_assert=>assert_equals( exp = `20270115`
                                        act = ls_invoice-issue_date ).

  ENDMETHOD.

  METHOD read_not_a_number.

    DATA lv_xml TYPE string.
    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA temp58 TYPE string_table.
    DATA temp32 LIKE LINE OF temp58.
    lv_xml = replace( val  = ltcl_samples=>expected( `minimal` )
                            sub  = `<ram:GrandTotalAmount>1428.00</ram:GrandTotalAmount>`
                            with = `<ram:GrandTotalAmount>much</ram:GrandTotalAmount>` ).

    ls_invoice = zabapdoc_cl_adoc_einv_cii=>read( bytes( lv_xml ) ).

    cl_abap_unit_assert=>assert_initial( ls_invoice-totals-gross_total ).
    CLEAR temp58.
    temp32 = `/CrossIndustryInvoice/SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/` &&
`SpecifiedTradeSettlementHeaderMonetarySummation/GrandTotalAmount much`.
    INSERT temp32 INTO TABLE temp58.
    cl_abap_unit_assert=>assert_equals(
        exp = temp58
        act = zabapdoc_cl_adoc_einv_cii=>skipped( ) ).

  ENDMETHOD.

  METHOD read_not_a_date.

    " eight digits that are no day of the calendar are no date
    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA lv_xml TYPE string.
    DATA temp60 TYPE string_table.
    DATA lt_text LIKE temp60.
    DATA lv_text LIKE LINE OF lt_text.
      DATA temp62 TYPE string_table.
      DATA temp33 LIKE LINE OF temp62.
    ls_invoice = ltcl_samples=>minimal( ).
    ls_invoice-issue_date = `20280229`.
    lv_xml = xml( ls_invoice ).
    cl_abap_unit_assert=>assert_equals( exp = `20280229`
                                        act = zabapdoc_cl_adoc_einv_cii=>read( bytes( lv_xml ) )-issue_date ).

    CLEAR temp60.
    INSERT `20270229` INTO TABLE temp60.
    INSERT `21000229` INTO TABLE temp60.
    INSERT `20270431` INTO TABLE temp60.
    INSERT `20271301` INTO TABLE temp60.
    INSERT `20270100` INTO TABLE temp60.
    INSERT `00000000` INTO TABLE temp60.
    lt_text = temp60.
    LOOP AT lt_text INTO lv_text.
      ls_invoice = zabapdoc_cl_adoc_einv_cii=>read( bytes( replace( val = lv_xml sub = `20280229` with = lv_text ) ) ).
      cl_abap_unit_assert=>assert_initial( act = ls_invoice-issue_date
                                           msg = lv_text ).
      CLEAR temp62.
      temp33 = |/CrossIndustryInvoice/ExchangedDocument/IssueDateTime/DateTimeString { lv_text }|.
      INSERT temp33 INTO TABLE temp62.
      cl_abap_unit_assert=>assert_equals(
          exp = temp62
          act = zabapdoc_cl_adoc_einv_cii=>skipped( ) ).
    ENDLOOP.

  ENDMETHOD.

  METHOD read_values_on_own_lines.

    " every code, identifier, number, date and indicator on a line of its own, indented,
    " as some serializers write it. XML Schema collapses the white space around them, and
    " the rules of EN 16931 compare with normalize-space( ): it is the same invoice
    DATA lv_xml TYPE string.
    DATA lv_wrapped TYPE string.
    DATA ls_expected TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    lv_xml = xml( ltcl_samples=>allowances_charges( ) ).
    lv_wrapped = replace( val   = lv_xml
                                regex = `(<[a-z]+:[A-Za-z]*(Code|ID|Amount|Quantity|Percent|Numeric|Date|DateTimeString|Indicator)( [^>]*)?>)([^<>]+)</`
                                with  = |$1\n      $4\n    </|
                                occ   = 0 ).
    cl_abap_unit_assert=>assert_differs( exp = lv_xml
                                         act = lv_wrapped ).

    ls_expected = zabapdoc_cl_adoc_einv_cii=>read( bytes( lv_xml ) ).
    ls_invoice = zabapdoc_cl_adoc_einv_cii=>read( bytes( lv_wrapped ) ).

    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv_cii=>skipped( ) ).
    cl_abap_unit_assert=>assert_equals( exp = ls_expected-issue_date
                                        act = ls_invoice-issue_date ).
    cl_abap_unit_assert=>assert_equals( exp = ls_expected-totals
                                        act = ls_invoice-totals ).
    cl_abap_unit_assert=>assert_equals( exp = ls_expected
                                        act = ls_invoice ).

  ENDMETHOD.

  METHOD read_blank_value.

    " BR-06 of EN 16931 tests normalize-space( ) of the seller name (BT-27): a name of
    " white space only is no name
    DATA lv_xml TYPE string.
    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    lv_xml = replace( val  = ltcl_samples=>expected( `minimal` )
                            sub  = `<ram:Name>ACME GmbH</ram:Name>`
                            with = |<ram:Name> \n </ram:Name>| ).

    ls_invoice = zabapdoc_cl_adoc_einv_cii=>read( bytes( lv_xml ) ).

    cl_abap_unit_assert=>assert_initial( ls_invoice-seller-name ).
    cl_abap_unit_assert=>assert_equals( exp = `Example AG`
                                        act = ls_invoice-buyer-name ).

    " a text keeps its white space: BR-DE-18 asks for the line feed behind a discount line
    lv_xml = replace( val  = ltcl_samples=>expected( `minimal` )
                      sub  = `<ram:Description>Payable within 30 days net</ram:Description>`
                      with = |<ram:Description>#SKONTO#TAGE=14#PROZENT=2.00#\n</ram:Description>| ).
    ls_invoice = zabapdoc_cl_adoc_einv_cii=>read( bytes( lv_xml ) ).
    cl_abap_unit_assert=>assert_equals( exp = |#SKONTO#TAGE=14#PROZENT=2.00#\n|
                                        act = ls_invoice-payment-terms ).

  ENDMETHOD.

  METHOD read_wrong_root.

    TRY.
        zabapdoc_cl_adoc_einv_cii=>read( bytes( `<Invoice><ID>1</ID></Invoice>` ) ).
        cl_abap_unit_assert=>fail( `a root other than CrossIndustryInvoice raises` ).
      CATCH zabapdoc_cx_adoc_einv_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD read_not_well_formed.

    TRY.
        zabapdoc_cl_adoc_einv_cii=>read( bytes( `<CrossIndustryInvoice><ExchangedDocument>` ) ).
        cl_abap_unit_assert=>fail( `XML that is not well-formed raises` ).
      CATCH zabapdoc_cx_adoc_einv_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD round_trip_samples.

    DATA temp64 TYPE ltcl_samples=>ty_t_sample.
    DATA ls_sample LIKE LINE OF temp64.
      DATA ls_expected LIKE ls_sample-invoice.
      DATA ls_read TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    temp64 = ltcl_samples=>samples( ).
    LOOP AT temp64 INTO ls_sample.
      " what the writer adds: the specification identifier, for XRECHNUNG a business process
      ls_expected = ls_sample-invoice.
      ls_expected-specification_id = zabapdoc_cl_adoc_einv_cii=>guideline_id( ls_sample-profile ).
      IF ls_expected-business_process IS INITIAL AND ls_sample-profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung.
        ls_expected-business_process = zabapdoc_cl_adoc_einv_cii=>business_process_xrechnung.
      ENDIF.

      ls_read = zabapdoc_cl_adoc_einv_cii=>read( zabapdoc_cl_adoc_einv_cii=>write(
                                                            invoice = ls_sample-invoice
                                                            profile = ls_sample-profile ) ).

      cl_abap_unit_assert=>assert_equals( exp = ls_expected
                                          act = ls_read
                                          msg = |written and read: { ls_sample-name }| ).
      cl_abap_unit_assert=>assert_initial( act = zabapdoc_cl_adoc_einv_cii=>skipped( )
                                           msg = |skipped: { ls_sample-name }| ).
    ENDLOOP.

  ENDMETHOD.

  METHOD samples_both_syntaxes.

    " every sample written as CII and read, written as UBL and read: the same data
    DATA temp65 TYPE ltcl_samples=>ty_t_sample.
    DATA ls_sample LIKE LINE OF temp65.
    temp65 = ltcl_samples=>samples( ).
    LOOP AT temp65 INTO ls_sample.
      cl_abap_unit_assert=>assert_equals(
          exp = zabapdoc_cl_adoc_einv_cii=>read( zabapdoc_cl_adoc_einv_cii=>write( invoice = ls_sample-invoice
                                                                                   profile = ls_sample-profile ) )
          act = zabapdoc_cl_adoc_einv_ubl=>read( zabapdoc_cl_adoc_einv_ubl=>write( invoice = ls_sample-invoice
                                                                                   profile = ls_sample-profile ) )
          msg = ls_sample-name ).
    ENDLOOP.

  ENDMETHOD.

  METHOD read_department.

    " a department as the contact point, when there is no person
    DATA lv_xml TYPE string.
    lv_xml = replace( val  = ltcl_samples=>expected( `minimal` )
                            sub  = `<ram:PersonName>Accounts receivable</ram:PersonName>`
                            with = `<ram:DepartmentName>Accounting</ram:DepartmentName>` ).

    cl_abap_unit_assert=>assert_equals( exp = `Accounting`
                                        act = zabapdoc_cl_adoc_einv_cii=>read( bytes( lv_xml ) )-seller-contact-name ).

  ENDMETHOD.

ENDCLASS.
