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
    TYPES ty_t_sample TYPE STANDARD TABLE OF ty_s_sample WITH EMPTY KEY.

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
    result = VALUE #( profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung
                      ( name = `minimal`            invoice = minimal( ) )
                      ( name = `allowances-charges` invoice = allowances_charges( ) )
                      ( name = `vat-rates`          invoice = vat_rates( ) ) ).

    " one per profile and document type more
    DATA(ls_invoice) = vat_rates( ).
    ls_invoice-number = `RE-2027-0004`.
    INSERT VALUE #( name    = `en16931-invoice`
                    profile = zabapdoc_cl_adoc_einv=>profiles-en16931
                    invoice = ls_invoice ) INTO TABLE result.

    ls_invoice = allowances_charges( ).
    ls_invoice-number = `GS-2027-0001`.
    ls_invoice-type_code = zabapdoc_cl_adoc_einv=>type_codes-credit_note.
    ls_invoice-t_preceding = VALUE #( ( number = `RE-2027-0002` issue_date = `20270115` ) ).
    INSERT VALUE #( name    = `en16931-credit-note`
                    profile = zabapdoc_cl_adoc_einv=>profiles-en16931
                    invoice = ls_invoice ) INTO TABLE result.

    ls_invoice = minimal( ).
    ls_invoice-number = `GS-2027-0002`.
    ls_invoice-type_code = zabapdoc_cl_adoc_einv=>type_codes-credit_note.
    ls_invoice-t_preceding = VALUE #( ( number = `RE-2027-0001` issue_date = `20270115` ) ).
    INSERT VALUE #( name    = `xrechnung-credit-note`
                    profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung
                    invoice = ls_invoice ) INTO TABLE result.

    " a corrected invoice, it names the one it corrects
    ls_invoice = minimal( ).
    ls_invoice-number = `RE-2027-0006`.
    ls_invoice-type_code = zabapdoc_cl_adoc_einv=>type_codes-corrected.
    ls_invoice-t_preceding = VALUE #( ( number = `RE-2027-0001` issue_date = `20270115` ) ).
    INSERT VALUE #( name    = `xrechnung-corrected`
                    profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung
                    invoice = ls_invoice ) INTO TABLE result.

    ls_invoice = vat_rates( ).
    ls_invoice-number = `RE-2027-0007`.
    ls_invoice-type_code = zabapdoc_cl_adoc_einv=>type_codes-self_billed.
    INSERT VALUE #( name    = `en16931-self-billed`
                    profile = zabapdoc_cl_adoc_einv=>profiles-en16931
                    invoice = ls_invoice ) INTO TABLE result.

    " the totals of calculate( ): the lines, allowances and charges without amounts
    ls_invoice = allowances_charges( ).
    ls_invoice-number = `RE-2027-0005`.
    LOOP AT ls_invoice-t_line REFERENCE INTO DATA(lr_line).
      CLEAR lr_line->net_amount.
    ENDLOOP.
    ls_invoice-t_line[ 1 ]-t_allowance_charge[ 1 ]-amount = 0.
    ls_invoice-t_allowance_charge[ 1 ]-amount = 0.
    CLEAR: ls_invoice-totals, ls_invoice-t_vat.
    INSERT VALUE #( name    = `xrechnung-calculated`
                    profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung
                    invoice = zabapdoc_cl_adoc_einv=>calculate( ls_invoice ) ) INTO TABLE result.

    " not subject to VAT: the category O, its rate in the breakdown only
    INSERT VALUE #( name    = `xrechnung-not-subject`
                    profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung
                    invoice = not_subject( ) ) INTO TABLE result.

    " the invoice of zabapdoc_cl_adoc_einv_demo, so the reference validators check it
    INSERT VALUE #( name    = `demo`
                    profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung
                    invoice = zabapdoc_cl_adoc_einv_demo=>invoice( ) ) INTO TABLE result.

  ENDMETHOD.

  METHOD zugferd.

    " the invoice with three VAT rates in each: what the profile has no place for is left out
    DATA(ls_invoice) = vat_rates( ).
    ls_invoice-number = `RE-2027-0011`.
    INSERT VALUE #( name = `minimum` profile = zabapdoc_cl_adoc_einv=>profiles-minimum invoice = ls_invoice )
           INTO TABLE result.
    ls_invoice-number = `RE-2027-0012`.
    INSERT VALUE #( name = `basic-wl` profile = zabapdoc_cl_adoc_einv=>profiles-basic_wl invoice = ls_invoice )
           INTO TABLE result.
    ls_invoice-number = `RE-2027-0013`.
    INSERT VALUE #( name = `basic` profile = zabapdoc_cl_adoc_einv=>profiles-basic invoice = ls_invoice )
           INTO TABLE result.
    " EXTENDED: the invoice with allowances and charges, all of it
    ls_invoice = allowances_charges( ).
    ls_invoice-number = `RE-2027-0014`.
    INSERT VALUE #( name = `extended` profile = zabapdoc_cl_adoc_einv=>profiles-extended invoice = ls_invoice )
           INTO TABLE result.

  ENDMETHOD.

  METHOD minimal.

    result = VALUE #(
      number          = `RE-2027-0001`
      issue_date      = `20270115`
      type_code       = zabapdoc_cl_adoc_einv=>type_codes-invoice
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

  METHOD allowances_charges.

    result = minimal( ).
    result-number = `RE-2027-0002`.
    result-t_line = VALUE #(
      ( id = `1` name = `Screw M8` description = `Steel, zinc plated` seller_item_id = `S-M8`
        quantity = 10 unit = `H87` gross_price = `52.00` price_discount = `2.00` net_price = `50.00`
        t_allowance_charge = VALUE #( ( charge = abap_false amount = `25.00` base_amount = `500.00` percent = 5
                                        reason = `Volume discount` reason_code = `95` ) )
        net_amount = `475.00` vat_category = `S` vat_rate = 19 )
      ( id = `2` name = `Assembly` quantity = 2 unit = `HUR` net_price = `120.00`
        t_allowance_charge = VALUE #( ( charge = abap_true amount = `10.00` reason = `Travel` reason_code = `ABK` ) )
        net_amount = `250.00` vat_category = `S` vat_rate = 19 ) ).
    result-t_allowance_charge = VALUE #(
      ( charge = abap_false amount = `72.50` base_amount = `725.00` percent = 10 vat_category = `S` vat_rate = 19
        reason = `Discount` reason_code = `95` )
      ( charge = abap_true amount = `15.00` vat_category = `S` vat_rate = 19 reason = `Freight` reason_code = `FC` ) ).
    result-totals = VALUE #( line_total = `725.00` allowance_total = `72.50` charge_total = `15.00`
                             net_total = `667.50` vat_total = `126.83` gross_total = `794.33` due = `794.33` ).
    result-t_vat = VALUE #( ( taxable_amount = `667.50` tax_amount = `126.83` category = `S` rate = 19 ) ).

  ENDMETHOD.

  METHOD vat_rates.

    result = minimal( ).
    result-number = `RE-2027-0003`.
    result-t_line = VALUE #(
      ( id = `1` name = `Pump` quantity = 1 unit = `C62` net_price = `100.00`
        net_amount = `100.00` vat_category = `S` vat_rate = 19 )
      ( id = `2` name = `Manual` quantity = 3 unit = `C62` net_price = `20.00`
        net_amount = `60.00` vat_category = `S` vat_rate = 7 )
      ( id = `3` name = `Training` quantity = 1 unit = `C62` net_price = `50.00`
        net_amount = `50.00` vat_category = `E` vat_rate = 0 ) ).
    result-t_vat = VALUE #(
      ( taxable_amount = `100.00` tax_amount = `19.00` category = `S` rate = 19 )
      ( taxable_amount = `60.00` tax_amount = `4.20` category = `S` rate = 7 )
      ( taxable_amount = `50.00` tax_amount = `0.00` category = `E` rate = 0
        exemption_reason = `Exempt training service` ) ).
    result-totals = VALUE #( line_total = `210.00` net_total = `210.00` vat_total = `23.20`
                             gross_total = `233.20` paid = `50.00` due = `183.20` ).

  ENDMETHOD.

  METHOD not_subject.

    result = minimal( ).
    result-number = `RE-2027-0006`.
    " no VAT identifier (BR-O-02), so the seller is identified by its registration (BR-CO-26)
    CLEAR result-seller-vat_id.
    result-seller-tax_id = `123/456/789`.
    result-seller-legal_id = VALUE #( id = `HRB 12345` ).
    result-t_line[ 1 ]-vat_category = `O`.
    result-t_line[ 1 ]-vat_rate = 0.
    result-t_vat = VALUE #( ( taxable_amount = `1200.00` category = `O` exemption_reason = `Not subject to VAT` ) ).
    result-totals = VALUE #( line_total = `1200.00` net_total = `1200.00` gross_total = `1200.00` due = `1200.00` ).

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

    DATA(lt_sample) = ltcl_samples=>samples( ).
    DATA(ls_sample) = lt_sample[ name = name ].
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

    DATA(ls_invoice) = ltcl_samples=>minimal( ).
    ls_invoice-type_code = zabapdoc_cl_adoc_einv=>type_codes-credit_note.

    cl_abap_unit_assert=>assert_char_cp( exp = `*<ram:TypeCode>381</ram:TypeCode>*`
                                         act = xml( ls_invoice ) ).

  ENDMETHOD.

  METHOD write_en16931.

    DATA(lv_xml) = xml( invoice = ltcl_samples=>minimal( )
                        profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ).

    cl_abap_unit_assert=>assert_char_cp( exp = `*<ram:ID>urn:cen.eu:en16931:2017</ram:ID>*`
                                         act = lv_xml ).

  ENDMETHOD.

  METHOD write_escapes_text.

    DATA(ls_invoice) = ltcl_samples=>minimal( ).
    ls_invoice-seller-name = `Smith & Sons <Ltd>`.

    cl_abap_unit_assert=>assert_char_cp( exp = `*<ram:Name>Smith &amp; Sons &lt;Ltd&gt;</ram:Name>*`
                                         act = xml( ls_invoice ) ).

  ENDMETHOD.

  METHOD write_not_subject_rate.

    " BR-DE-14: the VAT category rate (BT-119) of a VAT breakdown must be there, also for
    " the category O (not subject to VAT) - the XRechnung test suite writes 0
    " (01.04a-INVOICE_uncefact.xml). BR-O-05: the line (BT-152) has no rate
    DATA(lv_xml) = xml( ltcl_samples=>not_subject( ) ).

    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = count( val = lv_xml sub = `<ram:RateApplicablePercent>0</ram:RateApplicablePercent>` ) ).
    cl_abap_unit_assert=>assert_char_cp(
        exp = `*<ram:BasisAmount>1200.00</ram:BasisAmount>*<ram:CategoryCode>O</ram:CategoryCode>*<ram:RateApplicablePercent>*`
        act = lv_xml ).

  ENDMETHOD.

  METHOD write_one_tax_point_date.

    " CII-SR-461: only one TaxPointDate shall be present - the tax point date (BT-7) stands
    " in the first VAT breakdown only, as in the XRechnung test suite (02.01a-INVOICE_uncefact.xml)
    DATA(ls_invoice) = ltcl_samples=>vat_rates( ).
    ls_invoice-tax_point_date = `20270131`.

    DATA(lv_xml) = xml( ls_invoice ).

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
    DATA(ls_party) = VALUE zabapdoc_cl_adoc_einv=>ty_s_party(
      name               = `Example Factoring GmbH`
      trading_name       = `not in the role`
      t_id               = VALUE #( ( id = `P-1` ) )
      legal_id           = VALUE #( id = `HRB 1` )
      vat_id             = `DE111111111`
      tax_id             = `not in the role`
      legal_info         = `not in the role`
      electronic_address = VALUE #( id = `payee@acme.example` scheme = `EM` )
      address            = VALUE #( city = `Berlin` country = `DE` )
      contact            = VALUE #( name = `not in the role` ) ).
    DATA(ls_invoice) = ltcl_samples=>minimal( ).
    ls_invoice-payee = ls_party.
    ls_invoice-tax_representative = ls_party.
    ls_invoice-buyer-legal_info = `not in the role`.

    DATA(lv_xml) = xml( ls_invoice ).

    cl_abap_unit_assert=>assert_false( xsdbool( lv_xml CS `not in the role` ) ).
    DATA(ls_read) = zabapdoc_cl_adoc_einv_cii=>read( bytes( lv_xml ) ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE zabapdoc_cl_adoc_einv=>ty_s_party(
                                                  name     = ls_party-name
                                                  t_id     = ls_party-t_id
                                                  legal_id = ls_party-legal_id )
                                        act = ls_read-payee ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE zabapdoc_cl_adoc_einv=>ty_s_party(
                                                  name    = ls_party-name
                                                  vat_id  = ls_party-vat_id
                                                  address = ls_party-address )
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

    DATA(ls_invoice) = ltcl_samples=>minimal( ).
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

    LOOP AT ltcl_samples=>zugferd( ) INTO DATA(ls_sample).
      DATA(lv_xml) = xml( invoice = ls_sample-invoice
                          profile = ls_sample-profile ).
      DATA(ls_read) = zabapdoc_cl_adoc_einv_cii=>read( bytes( lv_xml ) ).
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
      cl_abap_unit_assert=>assert_equals( exp = xsdbool( ls_sample-profile = zabapdoc_cl_adoc_einv=>profiles-basic
                                                      OR ls_sample-profile = zabapdoc_cl_adoc_einv=>profiles-extended )
                                          act = xsdbool( ls_read-t_line IS NOT INITIAL )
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
    DATA(ls_invoice) = zabapdoc_cl_adoc_einv_demo=>invoice( ).
    CLEAR: ls_invoice-seller-legal_id, ls_invoice-buyer-legal_id.
    ls_invoice-seller-trading_name = `ACME`.
    ls_invoice-buyer-trading_name  = `Example`.
    DATA(lv_xml) = zabapdoc_cl_adoc_einv_context=>conv_get_string_by_xstring(
      zabapdoc_cl_adoc_einv_cii=>write( invoice = ls_invoice
                                        profile = zabapdoc_cl_adoc_einv=>profiles-minimum ) ).
    cl_abap_unit_assert=>assert_false( xsdbool( lv_xml CS `SpecifiedLegalOrganization` ) ).
    DATA(lt_path) = zabapdoc_cl_adoc_einv_cii=>left_out( invoice = ls_invoice
                                                         profile = zabapdoc_cl_adoc_einv=>profiles-minimum ).
    cl_abap_unit_assert=>assert_true( xsdbool( line_exists( lt_path[ table_line =
      `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/SellerTradeParty/SpecifiedLegalOrganization/TradingBusinessName` ] ) ) ).

  ENDMETHOD.

  METHOD several_preceding.

    " BASIC WL, BASIC and EXTENDED hold any number of preceding invoices (BG-3), the CII of
    " EN 16931 and XRechnung one: the others are left out, and left_out( ) says so
    DATA(ls_invoice) = zabapdoc_cl_adoc_einv_demo=>invoice( ).
    ls_invoice-type_code = zabapdoc_cl_adoc_einv=>type_codes-credit_note.
    ls_invoice-t_preceding = VALUE #( ( number = `RE-1` issue_date = `20261201` )
                                      ( number = `RE-2` )
                                      ( number = `RE-3` issue_date = `20261203` ) ).
    LOOP AT VALUE string_table( ( zabapdoc_cl_adoc_einv=>profiles-basic_wl )
                                ( zabapdoc_cl_adoc_einv=>profiles-basic )
                                ( zabapdoc_cl_adoc_einv=>profiles-extended ) ) INTO DATA(lv_profile).
      cl_abap_unit_assert=>assert_equals(
        act = zabapdoc_cl_adoc_einv_cii=>read( zabapdoc_cl_adoc_einv_cii=>write(
          invoice = ls_invoice
          profile = lv_profile ) )-t_preceding
        exp = ls_invoice-t_preceding
        msg = lv_profile ).
      DATA(lt_path) = zabapdoc_cl_adoc_einv_cii=>left_out( invoice = ls_invoice
                                                           profile = lv_profile ).
      LOOP AT lt_path TRANSPORTING NO FIELDS WHERE table_line CS `InvoiceReferencedDocument`.
        cl_abap_unit_assert=>fail( lv_profile ).
      ENDLOOP.
    ENDLOOP.

    LOOP AT VALUE string_table( ( zabapdoc_cl_adoc_einv=>profiles-en16931 )
                                ( zabapdoc_cl_adoc_einv=>profiles-xrechnung ) ) INTO lv_profile.
      cl_abap_unit_assert=>assert_equals(
        act = zabapdoc_cl_adoc_einv_cii=>read( zabapdoc_cl_adoc_einv_cii=>write(
          invoice = ls_invoice
          profile = lv_profile ) )-t_preceding
        exp = VALUE zabapdoc_cl_adoc_einv=>ty_t_preceding( ( number = `RE-1` issue_date = `20261201` ) )
        msg = lv_profile ).
      cl_abap_unit_assert=>assert_equals(
        act = zabapdoc_cl_adoc_einv_cii=>left_out( invoice = ls_invoice
                                                   profile = lv_profile )
        exp = VALUE string_table(
          ( `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/InvoiceReferencedDocument[2]` )
          ( `SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/InvoiceReferencedDocument[3]` ) )
        msg = lv_profile ).
      " UBL holds all of them in these two profiles: no finding, whatever the syntax will be
      LOOP AT zabapdoc_cl_adoc_einv=>validate_invoice( invoice = ls_invoice
                                                       profile = lv_profile )
           TRANSPORTING NO FIELDS WHERE rule = `NOT-IN-PROFILE`.
        cl_abap_unit_assert=>fail( lv_profile ).
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

  METHOD left_out.

    DATA(ls_invoice) = ltcl_samples=>vat_rates( ).

    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv_cii=>left_out(
                                             invoice = ls_invoice
                                             profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ) ).
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv_cii=>left_out(
                                             invoice = ls_invoice
                                             profile = zabapdoc_cl_adoc_einv=>profiles-extended ) ).
    DATA(lt_path) = zabapdoc_cl_adoc_einv_cii=>left_out( invoice = ls_invoice
                                                         profile = zabapdoc_cl_adoc_einv=>profiles-minimum ).
    " each path once, an element with its content as one
    cl_abap_unit_assert=>assert_equals(
        exp = 1
        act = REDUCE i( INIT n = 0
                        FOR lv_path IN lt_path
                        WHERE ( table_line = `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem` )
                        NEXT n = n + 1 ) ).
    cl_abap_unit_assert=>assert_false( xsdbool( line_exists(
        lt_path[ table_line = `SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem/AssociatedDocumentLineDocument` ] ) ) ).
    " the buyer's address: in the schema of MINIMUM, but not used
    cl_abap_unit_assert=>assert_true( xsdbool( line_exists(
        lt_path[ table_line = `SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement/BuyerTradeParty/PostalTradeAddress` ] ) ) ).

  ENDMETHOD.

  METHOD bytes.

    result = zabapdoc_cl_adoc_einv_context=>conv_get_xstring_by_string( val ).

  ENDMETHOD.

  METHOD read_expected_file.

    " the file the writer wrote: the invoice, with BT-23 and BT-24 the profile added
    DATA(ls_expected) = ltcl_samples=>allowances_charges( ).
    ls_expected-business_process = zabapdoc_cl_adoc_einv_cii=>business_process_xrechnung.
    ls_expected-specification_id = zabapdoc_cl_adoc_einv_cii=>guideline-xrechnung.

    cl_abap_unit_assert=>assert_equals(
        exp = ls_expected
        act = zabapdoc_cl_adoc_einv_cii=>read( bytes( ltcl_samples=>expected( `allowances-charges` ) ) ) ).
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv_cii=>skipped( ) ).

  ENDMETHOD.

  METHOD read_other_prefixes.

    DATA(lv_xml) = ltcl_samples=>expected( `minimal` ).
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

    DATA(lv_xml) = replace( val  = ltcl_samples=>expected( `minimal` )
                            sub  = `<ram:TypeCode>380</ram:TypeCode>`
                            with = `<ram:TypeCode>380</ram:TypeCode><ram:Purpose>Test<ram:Inner>x</ram:Inner></ram:Purpose>` ).

    DATA(ls_invoice) = zabapdoc_cl_adoc_einv_cii=>read( bytes( lv_xml ) ).

    " the element and everything inside it is left out, the rest is read
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `/CrossIndustryInvoice/ExchangedDocument/Purpose` ) )
                                        act = zabapdoc_cl_adoc_einv_cii=>skipped( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `380`
                                        act = ls_invoice-type_code ).
    cl_abap_unit_assert=>assert_equals( exp = `20270115`
                                        act = ls_invoice-issue_date ).

  ENDMETHOD.

  METHOD read_not_a_number.

    DATA(lv_xml) = replace( val  = ltcl_samples=>expected( `minimal` )
                            sub  = `<ram:GrandTotalAmount>1428.00</ram:GrandTotalAmount>`
                            with = `<ram:GrandTotalAmount>much</ram:GrandTotalAmount>` ).

    DATA(ls_invoice) = zabapdoc_cl_adoc_einv_cii=>read( bytes( lv_xml ) ).

    cl_abap_unit_assert=>assert_initial( ls_invoice-totals-gross_total ).
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE string_table(
          ( `/CrossIndustryInvoice/SupplyChainTradeTransaction/ApplicableHeaderTradeSettlement/` &&
            `SpecifiedTradeSettlementHeaderMonetarySummation/GrandTotalAmount much` ) )
        act = zabapdoc_cl_adoc_einv_cii=>skipped( ) ).

  ENDMETHOD.

  METHOD read_not_a_date.

    " eight digits that are no day of the calendar are no date
    DATA(ls_invoice) = ltcl_samples=>minimal( ).
    ls_invoice-issue_date = `20280229`.
    DATA(lv_xml) = xml( ls_invoice ).
    cl_abap_unit_assert=>assert_equals( exp = `20280229`
                                        act = zabapdoc_cl_adoc_einv_cii=>read( bytes( lv_xml ) )-issue_date ).

    DATA(lt_text) = VALUE string_table( ( `20270229` ) ( `21000229` ) ( `20270431` ) ( `20271301` ) ( `20270100` ) ( `00000000` ) ).
    LOOP AT lt_text INTO DATA(lv_text).
      ls_invoice = zabapdoc_cl_adoc_einv_cii=>read( bytes( replace( val = lv_xml sub = `20280229` with = lv_text ) ) ).
      cl_abap_unit_assert=>assert_initial( act = ls_invoice-issue_date
                                           msg = lv_text ).
      cl_abap_unit_assert=>assert_equals(
          exp = VALUE string_table( ( |/CrossIndustryInvoice/ExchangedDocument/IssueDateTime/DateTimeString { lv_text }| ) )
          act = zabapdoc_cl_adoc_einv_cii=>skipped( ) ).
    ENDLOOP.

  ENDMETHOD.

  METHOD read_values_on_own_lines.

    " every code, identifier, number, date and indicator on a line of its own, indented,
    " as some serializers write it. XML Schema collapses the white space around them, and
    " the rules of EN 16931 compare with normalize-space( ): it is the same invoice
    DATA(lv_xml) = xml( ltcl_samples=>allowances_charges( ) ).
    DATA(lv_wrapped) = replace( val   = lv_xml
                                regex = `(<[a-z]+:[A-Za-z]*(Code|ID|Amount|Quantity|Percent|Numeric|Date|DateTimeString|Indicator)( [^>]*)?>)([^<>]+)</`
                                with  = |$1\n      $4\n    </|
                                occ   = 0 ).
    cl_abap_unit_assert=>assert_differs( exp = lv_xml
                                         act = lv_wrapped ).

    DATA(ls_expected) = zabapdoc_cl_adoc_einv_cii=>read( bytes( lv_xml ) ).
    DATA(ls_invoice) = zabapdoc_cl_adoc_einv_cii=>read( bytes( lv_wrapped ) ).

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
    DATA(lv_xml) = replace( val  = ltcl_samples=>expected( `minimal` )
                            sub  = `<ram:Name>ACME GmbH</ram:Name>`
                            with = |<ram:Name> \n </ram:Name>| ).

    DATA(ls_invoice) = zabapdoc_cl_adoc_einv_cii=>read( bytes( lv_xml ) ).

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

    LOOP AT ltcl_samples=>samples( ) INTO DATA(ls_sample).
      " what the writer adds: the specification identifier, for XRECHNUNG a business process
      DATA(ls_expected) = ls_sample-invoice.
      ls_expected-specification_id = zabapdoc_cl_adoc_einv_cii=>guideline_id( ls_sample-profile ).
      IF ls_expected-business_process IS INITIAL AND ls_sample-profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung.
        ls_expected-business_process = zabapdoc_cl_adoc_einv_cii=>business_process_xrechnung.
      ENDIF.

      DATA(ls_read) = zabapdoc_cl_adoc_einv_cii=>read( zabapdoc_cl_adoc_einv_cii=>write(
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
    LOOP AT ltcl_samples=>samples( ) INTO DATA(ls_sample).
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
    DATA(lv_xml) = replace( val  = ltcl_samples=>expected( `minimal` )
                            sub  = `<ram:PersonName>Accounts receivable</ram:PersonName>`
                            with = `<ram:DepartmentName>Accounting</ram:DepartmentName>` ).

    cl_abap_unit_assert=>assert_equals( exp = `Accounting`
                                        act = zabapdoc_cl_adoc_einv_cii=>read( bytes( lv_xml ) )-seller-contact-name ).

  ENDMETHOD.

ENDCLASS.
