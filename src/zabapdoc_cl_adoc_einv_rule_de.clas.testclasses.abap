"! The rules of XRechnung: an invoice that breaks none, and for every rule one that
"! breaks it
CLASS ltcl_rule_de DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS valid_breaks_none FOR TESTING.
    METHODS parties           FOR TESTING.
    METHODS document          FOR TESTING.
    METHODS payment_terms     FOR TESTING.
    METHODS payment_means     FOR TESTING.
    METHODS direct_debit      FOR TESTING.
    METHODS allowances        FOR TESTING.
    METHODS line_rules        FOR TESTING.
    METHODS severities        FOR TESTING.

    "! An invoice XRechnung accepts
    CLASS-METHODS valid
      RETURNING
        VALUE(result) TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.

    "! The invoice breaks the rule - and that rule is reported
    CLASS-METHODS assert_breaks
      IMPORTING
        invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice
        rule    TYPE string.

ENDCLASS.


CLASS ltcl_rule_de IMPLEMENTATION.

  METHOD valid.

    result = VALUE #(
      number           = `RE-2027-0001`
      issue_date       = `20270115`
      type_code        = `380`
      currency         = `EUR`
      due_date         = `20270214`
      buyer_reference  = `04011000-12345-34`
      business_process = `urn:fdc:peppol.eu:2017:poacc:billing:01:1.0`
      specification_id = zabapdoc_cl_adoc_einv_rule_de=>specification_id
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

    DATA(lt_finding) = zabapdoc_cl_adoc_einv_rule_de=>check( invoice ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( line_exists( lt_finding[ rule = rule ] ) )
                                      msg = |{ rule } is not reported| ).

  ENDMETHOD.

  METHOD valid_breaks_none.

    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv_rule_de=>check( valid( ) ) ).
    " nor of the rules of EN 16931
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv_rule=>check( valid( ) ) ).

  ENDMETHOD.

  METHOD parties.

    DATA(ls_invoice) = valid( ).
    CLEAR ls_invoice-seller-contact.
    assert_breaks( invoice = ls_invoice rule = `BR-DE-2` ).
    assert_breaks( invoice = ls_invoice rule = `BR-DE-5` ).
    assert_breaks( invoice = ls_invoice rule = `BR-DE-6` ).
    assert_breaks( invoice = ls_invoice rule = `BR-DE-7` ).

    ls_invoice = valid( ).
    CLEAR: ls_invoice-seller-address-city, ls_invoice-seller-address-post_code,
           ls_invoice-buyer-address-city, ls_invoice-buyer-address-post_code.
    assert_breaks( invoice = ls_invoice rule = `BR-DE-3` ).
    assert_breaks( invoice = ls_invoice rule = `BR-DE-4` ).
    assert_breaks( invoice = ls_invoice rule = `BR-DE-8` ).
    assert_breaks( invoice = ls_invoice rule = `BR-DE-9` ).

    ls_invoice = valid( ).
    ls_invoice-delivery-address-country = `DE`.
    assert_breaks( invoice = ls_invoice rule = `BR-DE-10` ).
    assert_breaks( invoice = ls_invoice rule = `BR-DE-11` ).

    ls_invoice = valid( ).
    CLEAR ls_invoice-seller-vat_id.
    assert_breaks( invoice = ls_invoice rule = `BR-DE-16` ).

    ls_invoice = valid( ).
    ls_invoice-seller-contact-phone = `+49 ext`.
    assert_breaks( invoice = ls_invoice rule = `BR-DE-27` ).

    ls_invoice = valid( ).
    DATA(lt_email) = VALUE string_table( ( `ar.acme.example` ) ( `ar@acme` ) ( `a b@acme.example` )
                                         ( `ar@@acme.example` ) ( `ar@acme..example` ) ( `@acme.example` ) ).
    LOOP AT lt_email INTO DATA(lv_email).
      ls_invoice-seller-contact-email = lv_email.
      assert_breaks( invoice = ls_invoice rule = `BR-DE-28` ).
    ENDLOOP.

    ls_invoice = valid( ).
    CLEAR: ls_invoice-seller-electronic_address, ls_invoice-buyer-electronic_address.
    assert_breaks( invoice = ls_invoice rule = `PEPPOL-EN16931-R010` ).
    assert_breaks( invoice = ls_invoice rule = `PEPPOL-EN16931-R020` ).

  ENDMETHOD.

  METHOD document.

    DATA(ls_invoice) = valid( ).
    CLEAR ls_invoice-buyer_reference.
    assert_breaks( invoice = ls_invoice rule = `BR-DE-15` ).

    ls_invoice = valid( ).
    ls_invoice-type_code = `383`.
    assert_breaks( invoice = ls_invoice rule = `BR-DE-17` ).

    ls_invoice = valid( ).
    ls_invoice-specification_id = `urn:cen.eu:en16931:2017`.
    assert_breaks( invoice = ls_invoice rule = `BR-DE-21` ).

    ls_invoice = valid( ).
    ls_invoice-t_attachment = VALUE #( ( id = `1` filename = `a.pdf` ) ( id = `2` filename = `a.pdf` ) ).
    assert_breaks( invoice = ls_invoice rule = `BR-DE-22` ).
    " the path names the attachment that repeats the name
    ls_invoice-t_attachment = VALUE #( ( id = `1` filename = `b.pdf` ) ( id = `2` filename = `a.pdf` )
                                       ( id = `3` filename = `b.pdf` ) ).
    DATA(lt_finding) = zabapdoc_cl_adoc_einv_rule_de=>check( ls_invoice ).
    cl_abap_unit_assert=>assert_equals( exp = `T_ATTACHMENT[3]-FILENAME`
                                        act = lt_finding[ rule = `BR-DE-22` ]-path ).

    ls_invoice = valid( ).
    ls_invoice-type_code = `384`.
    assert_breaks( invoice = ls_invoice rule = `BR-DE-26` ).

    ls_invoice = valid( ).
    CLEAR ls_invoice-delivery-date.
    assert_breaks( invoice = ls_invoice rule = `BR-DE-TMP-32` ).

    ls_invoice = valid( ).
    ls_invoice-t_attachment = VALUE #( ( id = `1` uri = `www.acme.example/ts.pdf` ) ).
    assert_breaks( invoice = ls_invoice rule = `BR-TMP-2` ).
    ls_invoice-t_attachment = VALUE #( ( id = `1` uri = `https://acme.example/ts.pdf` ) ).
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv_rule_de=>check( ls_invoice ) ).

    ls_invoice = valid( ).
    CLEAR ls_invoice-business_process.
    assert_breaks( invoice = ls_invoice rule = `PEPPOL-EN16931-R001` ).

    ls_invoice = valid( ).
    ls_invoice-tax_currency = `EUR`.
    assert_breaks( invoice = ls_invoice rule = `PEPPOL-EN16931-R005` ).

    ls_invoice = valid( ).
    ls_invoice-tax_currency = `USD`.
    ls_invoice-totals-vat_total_tax_currency = -1.
    assert_breaks( invoice = ls_invoice rule = `PEPPOL-EN16931-R055` ).

  ENDMETHOD.

  METHOD payment_terms.

    " discount lines of the form XRechnung gives, the terms ending with a line feed
    DATA(ls_invoice) = valid( ).
    ls_invoice-payment-terms = |#SKONTO#TAGE=14#PROZENT=2.00#\n#SKONTO#TAGE=7#PROZENT=3.00#BASISBETRAG=-12.50#\n|.
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv_rule_de=>check( ls_invoice ) ).

    DATA(lt_terms) = VALUE string_table( ( |#SKONTO#TAGE=14#PROZENT=2#\n| )
                                         ( |#SKONTO#TAGE=X#PROZENT=2.00#\n| )
                                         ( |#RABATT#TAGE=14#PROZENT=2.00#\n| )
                                         ( |#SKONTO#TAGE=14#PROZENT=2.00#| ) ).
    LOOP AT lt_terms INTO DATA(lv_terms).
      ls_invoice-payment-terms = lv_terms.
      assert_breaks( invoice = ls_invoice rule = `BR-DE-18` ).
    ENDLOOP.

  ENDMETHOD.

  METHOD payment_means.

    DATA(ls_invoice) = valid( ).
    CLEAR ls_invoice-payment-means_code.
    assert_breaks( invoice = ls_invoice rule = `BR-DE-1` ).

    ls_invoice = valid( ).
    ls_invoice-payment-t_account = VALUE #( ( id = `DE00100000000123456789` ) ).
    assert_breaks( invoice = ls_invoice rule = `BR-DE-19` ).

    ls_invoice = valid( ).
    CLEAR ls_invoice-payment-t_account.
    assert_breaks( invoice = ls_invoice rule = `BR-DE-23-a` ).

    ls_invoice = valid( ).
    ls_invoice-payment-card-number = `1234`.
    assert_breaks( invoice = ls_invoice rule = `BR-DE-23-b` ).

    ls_invoice = valid( ).
    ls_invoice-payment-means_code = `48`.
    assert_breaks( invoice = ls_invoice rule = `BR-DE-24-a` ).
    assert_breaks( invoice = ls_invoice rule = `BR-DE-24-b` ).

    ls_invoice-payment-means_code = `59`.
    assert_breaks( invoice = ls_invoice rule = `BR-DE-25-a` ).
    assert_breaks( invoice = ls_invoice rule = `BR-DE-25-b` ).
    assert_breaks( invoice = ls_invoice rule = `PEPPOL-EN16931-R061` ).

  ENDMETHOD.

  METHOD direct_debit.

    DATA(ls_invoice) = valid( ).
    ls_invoice-payment = VALUE #( means_code = `59`
                                  mandate    = VALUE #( id              = `MANDATE-1`
                                                        creditor_id     = `DE98ZZZ09999999999`
                                                        debited_account = `DE02500105170137075030` ) ).
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_einv_rule_de=>check( ls_invoice ) ).

    DATA(ls_broken) = ls_invoice.
    ls_broken-payment-mandate-debited_account = `DE00500105170137075030`.
    assert_breaks( invoice = ls_broken rule = `BR-DE-20` ).

    ls_broken = ls_invoice.
    CLEAR ls_broken-payment-mandate-creditor_id.
    assert_breaks( invoice = ls_broken rule = `BR-DE-30` ).

    ls_broken = ls_invoice.
    CLEAR ls_broken-payment-mandate-debited_account.
    assert_breaks( invoice = ls_broken rule = `BR-DE-31` ).

  ENDMETHOD.

  METHOD allowances.

    DATA(ls_invoice) = valid( ).
    ls_invoice-t_allowance_charge = VALUE #( ( charge = abap_false amount = `10.00` base_amount = `1200.00` percent = 1
                                               vat_category = `S` vat_rate = 19 reason = `Discount` ) ).
    assert_breaks( invoice = ls_invoice rule = `PEPPOL-EN16931-R040` ).

    ls_invoice-t_allowance_charge = VALUE #( ( charge = abap_false amount = `10.00` percent = 1
                                               vat_category = `S` vat_rate = 19 reason = `Discount` ) ).
    assert_breaks( invoice = ls_invoice rule = `PEPPOL-EN16931-R041` ).

    ls_invoice-t_allowance_charge = VALUE #( ( charge = abap_false amount = `10.00` base_amount = `1000.00`
                                               vat_category = `S` vat_rate = 19 reason = `Discount` ) ).
    assert_breaks( invoice = ls_invoice rule = `PEPPOL-EN16931-R042` ).

  ENDMETHOD.

  METHOD line_rules.

    DATA(ls_invoice) = valid( ).
    ls_invoice-t_line[ 1 ]-gross_price = `110.00`.
    ls_invoice-t_line[ 1 ]-price_discount = `5.00`.
    assert_breaks( invoice = ls_invoice rule = `PEPPOL-EN16931-R046` ).

    ls_invoice = valid( ).
    ls_invoice-period_start = `20270101`.
    ls_invoice-period_end = `20270131`.
    ls_invoice-t_line[ 1 ]-period_start = `20261231`.
    ls_invoice-t_line[ 1 ]-period_end = `20270201`.
    assert_breaks( invoice = ls_invoice rule = `PEPPOL-EN16931-R110` ).
    assert_breaks( invoice = ls_invoice rule = `PEPPOL-EN16931-R111` ).

    ls_invoice = valid( ).
    ls_invoice-t_line[ 1 ]-net_amount = `1100.00`.
    assert_breaks( invoice = ls_invoice rule = `PEPPOL-EN16931-R120` ).

    ls_invoice = valid( ).
    ls_invoice-t_line[ 1 ]-price_base_quantity = -1.
    assert_breaks( invoice = ls_invoice rule = `PEPPOL-EN16931-R121` ).

    ls_invoice = valid( ).
    ls_invoice-t_line[ 1 ]-price_base_quantity = 1.
    ls_invoice-t_line[ 1 ]-price_base_unit = `H87`.
    assert_breaks( invoice = ls_invoice rule = `PEPPOL-EN16931-R130` ).

  ENDMETHOD.

  METHOD severities.

    " as XRechnung grades them: BR-DE-17 a warning, BR-DE-15 an error
    DATA(ls_invoice) = valid( ).
    ls_invoice-type_code = `383`.
    CLEAR ls_invoice-buyer_reference.
    DATA(lt_finding) = zabapdoc_cl_adoc_einv_rule_de=>check( ls_invoice ).

    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_einv=>severity-warning
                                        act = lt_finding[ rule = `BR-DE-17` ]-severity ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_einv=>severity-error
                                        act = lt_finding[ rule = `BR-DE-15` ]-severity ).

  ENDMETHOD.

ENDCLASS.
