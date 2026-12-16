"! <p class="shorttext synchronized">einvoice - the business rules of EN 16931</p>
"! The business rules of EN 16931, checked on the model - so they hold for CII and UBL
"! alike. One method per rule, named after it; its ABAP Doc says in one sentence what the
"! rule demands. Code and texts are this repository's own: the rules are written from
"! the standard, the Schematron of CEN is not translated.
"! Rules on the presence of an amount, a quantity, a price or a rate, and on the
"! decimals of an amount, hold by the types of the model - a number of the model is
"! never missing and an amount has 2 decimals. AGENTS.md lists them.
CLASS zabaputil_cl_util_einv_rule DEFINITION
  PUBLIC
  FINAL
  CREATE PRIVATE.

  PUBLIC SECTION.

    "! The rules of EN 16931 the invoice breaks
    "! @parameter invoice | the invoice
    "! @parameter result  | one finding per rule and place that is broken; empty when none is
    CLASS-METHODS check
      IMPORTING
        invoice       TYPE zabaputil_cl_util_einv=>ty_s_invoice
      RETURNING
        VALUE(result) TYPE zabaputil_cl_util_einv=>ty_t_finding.

  PROTECTED SECTION.

  PRIVATE SECTION.

    DATA ms_invoice TYPE zabaputil_cl_util_einv=>ty_s_invoice.
    DATA mt_finding TYPE zabaputil_cl_util_einv=>ty_t_finding.

    "! A finding of the severity error
    METHODS add
      IMPORTING
        rule TYPE string
        term TYPE string
        path TYPE string
        text TYPE string.

    "! The path of a line: T_LINE[n]
    CLASS-METHODS line_path
      IMPORTING
        index         TYPE i
      RETURNING
        VALUE(result) TYPE string.

    " ---- the presence rules ----
    "! An invoice has a specification identifier (BT-24)
    METHODS br_01.
    "! An invoice has an invoice number (BT-1)
    METHODS br_02.
    "! An invoice has an issue date (BT-2)
    METHODS br_03.
    "! An invoice has a type code (BT-3)
    METHODS br_04.
    "! An invoice has a currency code (BT-5)
    METHODS br_05.
    "! An invoice names the seller (BT-27)
    METHODS br_06.
    "! An invoice names the buyer (BT-44)
    METHODS br_07.
    "! An invoice has the postal address of the seller (BG-5)
    METHODS br_08.
    "! The postal address of the seller has a country code (BT-40)
    METHODS br_09.
    "! An invoice has the postal address of the buyer (BG-8)
    METHODS br_10.
    "! The postal address of the buyer has a country code (BT-55)
    METHODS br_11.
    "! An invoice has at least one line (BG-25)
    METHODS br_16.
    "! A payee (BG-10) has a name (BT-59)
    METHODS br_17.
    "! A tax representative (BG-11) has a name (BT-62)
    METHODS br_18.
    "! A tax representative (BG-11) has a postal address (BG-12)
    METHODS br_19.
    "! The postal address of a tax representative has a country code (BT-69)
    METHODS br_20.
    "! Every line has an identifier (BT-126)
    METHODS br_21.
    "! Every line has a unit of measure for its quantity (BT-130)
    METHODS br_23.
    "! Every line names its item (BT-153)
    METHODS br_25.
    "! The net price of an item (BT-146) is not negative
    METHODS br_27.
    "! The gross price of an item (BT-148) is not negative
    METHODS br_28.
    "! The invoicing period (BG-14) does not end before it starts
    METHODS br_29.
    "! The period of a line (BG-26) does not end before it starts
    METHODS br_30.
    "! An allowance on document level has a VAT category (BT-95)
    METHODS br_32.
    "! An allowance on document level has a reason (BT-97) or a reason code (BT-98)
    METHODS br_33.
    "! A charge on document level has a VAT category (BT-102)
    METHODS br_37.
    "! A charge on document level has a reason (BT-104) or a reason code (BT-105)
    METHODS br_38.
    "! An allowance of a line has a reason (BT-139) or a reason code (BT-140)
    METHODS br_42.
    "! A charge of a line has a reason (BT-144) or a reason code (BT-145)
    METHODS br_44.
    "! Every row of the VAT breakdown has a VAT category (BT-118)
    METHODS br_47.
    "! Payment instructions (BG-16) have a payment means code (BT-81)
    METHODS br_49.
    "! A credit transfer (BG-17) has an account identifier (BT-84)
    METHODS br_50.
    "! Payment card information (BG-18) has the card's account number (BT-87)
    METHODS br_51.
    "! An additional supporting document (BG-24) has a reference (BT-122)
    METHODS br_52.
    "! With a VAT accounting currency (BT-6) the VAT total in it (BT-111) is given
    METHODS br_53.
    "! An item attribute (BG-32) has a name (BT-160) and a value (BT-161)
    METHODS br_54.
    "! A preceding invoice reference (BG-3) has the number of that invoice (BT-25)
    METHODS br_55.
    "! A tax representative (BG-11) has a VAT identifier (BT-63)
    METHODS br_56.
    "! A deliver-to address (BG-15) has a country code (BT-80)
    METHODS br_57.
    "! A credit transfer as payment means (30, 58) has an account identifier (BT-84)
    METHODS br_61.
    "! The electronic address of the seller (BT-34) has its scheme (BT-34-1)
    METHODS br_62.
    "! The electronic address of the buyer (BT-49) has its scheme (BT-49-1)
    METHODS br_63.
    "! A standard identifier of an item (BT-157) has its scheme (BT-157-1)
    METHODS br_64.
    "! A classification of an item (BT-158) has its scheme (BT-158-1)
    METHODS br_65.

ENDCLASS.


CLASS zabaputil_cl_util_einv_rule IMPLEMENTATION.

  METHOD check.

    DATA(lo_rule) = NEW zabaputil_cl_util_einv_rule( ).
    lo_rule->ms_invoice = invoice.

    lo_rule->br_01( ).
    lo_rule->br_02( ).
    lo_rule->br_03( ).
    lo_rule->br_04( ).
    lo_rule->br_05( ).
    lo_rule->br_06( ).
    lo_rule->br_07( ).
    lo_rule->br_08( ).
    lo_rule->br_09( ).
    lo_rule->br_10( ).
    lo_rule->br_11( ).
    lo_rule->br_16( ).
    lo_rule->br_17( ).
    lo_rule->br_18( ).
    lo_rule->br_19( ).
    lo_rule->br_20( ).
    lo_rule->br_21( ).
    lo_rule->br_23( ).
    lo_rule->br_25( ).
    lo_rule->br_27( ).
    lo_rule->br_28( ).
    lo_rule->br_29( ).
    lo_rule->br_30( ).
    lo_rule->br_32( ).
    lo_rule->br_33( ).
    lo_rule->br_37( ).
    lo_rule->br_38( ).
    lo_rule->br_42( ).
    lo_rule->br_44( ).
    lo_rule->br_47( ).
    lo_rule->br_49( ).
    lo_rule->br_50( ).
    lo_rule->br_51( ).
    lo_rule->br_52( ).
    lo_rule->br_53( ).
    lo_rule->br_54( ).
    lo_rule->br_55( ).
    lo_rule->br_56( ).
    lo_rule->br_57( ).
    lo_rule->br_61( ).
    lo_rule->br_62( ).
    lo_rule->br_63( ).
    lo_rule->br_64( ).
    lo_rule->br_65( ).

    result = lo_rule->mt_finding.

  ENDMETHOD.

  METHOD add.

    INSERT VALUE #( rule     = rule
                    severity = zabaputil_cl_util_einv=>severity-error
                    term     = term
                    path     = path
                    text     = text ) INTO TABLE mt_finding.

  ENDMETHOD.

  METHOD line_path.

    result = |T_LINE[{ index }]|.

  ENDMETHOD.

  METHOD br_01.

    IF ms_invoice-specification_id IS INITIAL.
      add( rule = `BR-01` term = `BT-24` path = `SPECIFICATION_ID`
           text = `The invoice does not say which specification it follows.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_02.

    IF ms_invoice-number IS INITIAL.
      add( rule = `BR-02` term = `BT-1` path = `NUMBER` text = `The invoice has no number.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_03.

    IF ms_invoice-issue_date IS INITIAL.
      add( rule = `BR-03` term = `BT-2` path = `ISSUE_DATE` text = `The invoice has no issue date.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_04.

    IF ms_invoice-type_code IS INITIAL.
      add( rule = `BR-04` term = `BT-3` path = `TYPE_CODE` text = `The invoice has no type code.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_05.

    IF ms_invoice-currency IS INITIAL.
      add( rule = `BR-05` term = `BT-5` path = `CURRENCY` text = `The invoice has no currency.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_06.

    IF ms_invoice-seller-name IS INITIAL.
      add( rule = `BR-06` term = `BT-27` path = `SELLER-NAME` text = `The seller has no name.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_07.

    IF ms_invoice-buyer-name IS INITIAL.
      add( rule = `BR-07` term = `BT-44` path = `BUYER-NAME` text = `The buyer has no name.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_08.

    IF ms_invoice-seller-address IS INITIAL.
      add( rule = `BR-08` term = `BG-5` path = `SELLER-ADDRESS` text = `The seller has no postal address.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_09.

    IF ms_invoice-seller-address-country IS INITIAL.
      add( rule = `BR-09` term = `BT-40` path = `SELLER-ADDRESS-COUNTRY`
           text = `The address of the seller has no country.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_10.

    IF ms_invoice-buyer-address IS INITIAL.
      add( rule = `BR-10` term = `BG-8` path = `BUYER-ADDRESS` text = `The buyer has no postal address.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_11.

    IF ms_invoice-buyer-address-country IS INITIAL.
      add( rule = `BR-11` term = `BT-55` path = `BUYER-ADDRESS-COUNTRY`
           text = `The address of the buyer has no country.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_16.

    IF ms_invoice-t_line IS INITIAL.
      add( rule = `BR-16` term = `BG-25` path = `T_LINE` text = `The invoice has no line.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_17.

    IF ms_invoice-payee IS NOT INITIAL AND ms_invoice-payee-name IS INITIAL.
      add( rule = `BR-17` term = `BT-59` path = `PAYEE-NAME` text = `The payee has no name.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_18.

    IF ms_invoice-tax_representative IS NOT INITIAL AND ms_invoice-tax_representative-name IS INITIAL.
      add( rule = `BR-18` term = `BT-62` path = `TAX_REPRESENTATIVE-NAME`
           text = `The tax representative has no name.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_19.

    IF ms_invoice-tax_representative IS NOT INITIAL AND ms_invoice-tax_representative-address IS INITIAL.
      add( rule = `BR-19` term = `BG-12` path = `TAX_REPRESENTATIVE-ADDRESS`
           text = `The tax representative has no postal address.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_20.

    IF     ms_invoice-tax_representative-address IS NOT INITIAL
       AND ms_invoice-tax_representative-address-country IS INITIAL.
      add( rule = `BR-20` term = `BT-69` path = `TAX_REPRESENTATIVE-ADDRESS-COUNTRY`
           text = `The address of the tax representative has no country.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_21.

    LOOP AT ms_invoice-t_line INTO DATA(ls_line) WHERE id IS INITIAL.
      add( rule = `BR-21` term = `BT-126` path = |{ line_path( sy-tabix ) }-ID| text = `A line has no identifier.` ).
    ENDLOOP.

  ENDMETHOD.

  METHOD br_23.

    LOOP AT ms_invoice-t_line INTO DATA(ls_line) WHERE unit IS INITIAL.
      add( rule = `BR-23` term = `BT-130` path = |{ line_path( sy-tabix ) }-UNIT|
           text = |Line { ls_line-id } has no unit of measure.| ).
    ENDLOOP.

  ENDMETHOD.

  METHOD br_25.

    LOOP AT ms_invoice-t_line INTO DATA(ls_line) WHERE name IS INITIAL.
      add( rule = `BR-25` term = `BT-153` path = |{ line_path( sy-tabix ) }-NAME|
           text = |Line { ls_line-id } does not name its item.| ).
    ENDLOOP.

  ENDMETHOD.

  METHOD br_27.

    LOOP AT ms_invoice-t_line INTO DATA(ls_line) WHERE net_price < 0.
      add( rule = `BR-27` term = `BT-146` path = |{ line_path( sy-tabix ) }-NET_PRICE|
           text = |The net price of line { ls_line-id } is negative.| ).
    ENDLOOP.

  ENDMETHOD.

  METHOD br_28.

    LOOP AT ms_invoice-t_line INTO DATA(ls_line) WHERE gross_price < 0.
      add( rule = `BR-28` term = `BT-148` path = |{ line_path( sy-tabix ) }-GROSS_PRICE|
           text = |The gross price of line { ls_line-id } is negative.| ).
    ENDLOOP.

  ENDMETHOD.

  METHOD br_29.

    IF     ms_invoice-period_start IS NOT INITIAL AND ms_invoice-period_end IS NOT INITIAL
       AND ms_invoice-period_end < ms_invoice-period_start.
      add( rule = `BR-29` term = `BT-74` path = `PERIOD_END` text = `The invoicing period ends before it starts.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_30.

    LOOP AT ms_invoice-t_line INTO DATA(ls_line)
         WHERE period_start IS NOT INITIAL AND period_end IS NOT INITIAL.
      IF ls_line-period_end < ls_line-period_start.
        add( rule = `BR-30` term = `BT-135` path = |{ line_path( sy-tabix ) }-PERIOD_END|
             text = |The period of line { ls_line-id } ends before it starts.| ).
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD br_32.

    LOOP AT ms_invoice-t_allowance_charge INTO DATA(ls_charge) WHERE charge = abap_false AND vat_category IS INITIAL.
      add( rule = `BR-32` term = `BT-95` path = |T_ALLOWANCE_CHARGE[{ sy-tabix }]-VAT_CATEGORY|
           text = `An allowance on the document has no VAT category.` ).
    ENDLOOP.

  ENDMETHOD.

  METHOD br_33.

    LOOP AT ms_invoice-t_allowance_charge INTO DATA(ls_charge)
         WHERE charge = abap_false AND reason IS INITIAL AND reason_code IS INITIAL.
      add( rule = `BR-33` term = `BT-97` path = |T_ALLOWANCE_CHARGE[{ sy-tabix }]-REASON|
           text = `An allowance on the document gives no reason.` ).
    ENDLOOP.

  ENDMETHOD.

  METHOD br_37.

    LOOP AT ms_invoice-t_allowance_charge INTO DATA(ls_charge) WHERE charge = abap_true AND vat_category IS INITIAL.
      add( rule = `BR-37` term = `BT-102` path = |T_ALLOWANCE_CHARGE[{ sy-tabix }]-VAT_CATEGORY|
           text = `A charge on the document has no VAT category.` ).
    ENDLOOP.

  ENDMETHOD.

  METHOD br_38.

    LOOP AT ms_invoice-t_allowance_charge INTO DATA(ls_charge)
         WHERE charge = abap_true AND reason IS INITIAL AND reason_code IS INITIAL.
      add( rule = `BR-38` term = `BT-104` path = |T_ALLOWANCE_CHARGE[{ sy-tabix }]-REASON|
           text = `A charge on the document gives no reason.` ).
    ENDLOOP.

  ENDMETHOD.

  METHOD br_42.

    LOOP AT ms_invoice-t_line INTO DATA(ls_line).
      DATA(lv_line) = sy-tabix.
      LOOP AT ls_line-t_allowance_charge INTO DATA(ls_charge)
           WHERE charge = abap_false AND reason IS INITIAL AND reason_code IS INITIAL.
        add( rule = `BR-42` term = `BT-139` path = |{ line_path( lv_line ) }-T_ALLOWANCE_CHARGE[{ sy-tabix }]-REASON|
             text = |An allowance of line { ls_line-id } gives no reason.| ).
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

  METHOD br_44.

    LOOP AT ms_invoice-t_line INTO DATA(ls_line).
      DATA(lv_line) = sy-tabix.
      LOOP AT ls_line-t_allowance_charge INTO DATA(ls_charge)
           WHERE charge = abap_true AND reason IS INITIAL AND reason_code IS INITIAL.
        add( rule = `BR-44` term = `BT-144` path = |{ line_path( lv_line ) }-T_ALLOWANCE_CHARGE[{ sy-tabix }]-REASON|
             text = |A charge of line { ls_line-id } gives no reason.| ).
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

  METHOD br_47.

    LOOP AT ms_invoice-t_vat INTO DATA(ls_vat) WHERE category IS INITIAL.
      add( rule = `BR-47` term = `BT-118` path = |T_VAT[{ sy-tabix }]-CATEGORY|
           text = `A row of the VAT breakdown has no VAT category.` ).
    ENDLOOP.

  ENDMETHOD.

  METHOD br_49.

    DATA(ls_payment) = ms_invoice-payment.
    CLEAR ls_payment-terms.
    IF ls_payment IS NOT INITIAL AND ls_payment-means_code IS INITIAL.
      add( rule = `BR-49` term = `BT-81` path = `PAYMENT-MEANS_CODE`
           text = `The payment instructions have no payment means code.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_50.

    LOOP AT ms_invoice-payment-t_account INTO DATA(ls_account) WHERE id IS INITIAL.
      add( rule = `BR-50` term = `BT-84` path = |PAYMENT-T_ACCOUNT[{ sy-tabix }]-ID|
           text = `A credit transfer has no account identifier.` ).
    ENDLOOP.

  ENDMETHOD.

  METHOD br_51.

    IF ms_invoice-payment-card IS NOT INITIAL AND ms_invoice-payment-card-number IS INITIAL.
      add( rule = `BR-51` term = `BT-87` path = `PAYMENT-CARD-NUMBER`
           text = `The payment card has no account number.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_52.

    LOOP AT ms_invoice-t_attachment INTO DATA(ls_attachment) WHERE id IS INITIAL.
      add( rule = `BR-52` term = `BT-122` path = |T_ATTACHMENT[{ sy-tabix }]-ID|
           text = `A supporting document has no reference.` ).
    ENDLOOP.

  ENDMETHOD.

  METHOD br_53.

    " a total of zero is no total when the VAT total itself is not zero
    IF     ms_invoice-tax_currency IS NOT INITIAL
       AND ms_invoice-totals-vat_total_tax_currency IS INITIAL
       AND ms_invoice-totals-vat_total IS NOT INITIAL.
      add( rule = `BR-53` term = `BT-111` path = `TOTALS-VAT_TOTAL_TAX_CURRENCY`
           text = `The VAT total in the VAT accounting currency is missing.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_54.

    LOOP AT ms_invoice-t_line INTO DATA(ls_line).
      DATA(lv_line) = sy-tabix.
      LOOP AT ls_line-t_attribute INTO DATA(ls_attribute) WHERE name IS INITIAL OR value IS INITIAL.
        add( rule = `BR-54` term = `BG-32` path = |{ line_path( lv_line ) }-T_ATTRIBUTE[{ sy-tabix }]|
             text = |An attribute of the item of line { ls_line-id } lacks its name or its value.| ).
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

  METHOD br_55.

    LOOP AT ms_invoice-t_preceding INTO DATA(ls_preceding) WHERE number IS INITIAL.
      add( rule = `BR-55` term = `BT-25` path = |T_PRECEDING[{ sy-tabix }]-NUMBER|
           text = `A reference to a preceding invoice has no invoice number.` ).
    ENDLOOP.

  ENDMETHOD.

  METHOD br_56.

    IF ms_invoice-tax_representative IS NOT INITIAL AND ms_invoice-tax_representative-vat_id IS INITIAL.
      add( rule = `BR-56` term = `BT-63` path = `TAX_REPRESENTATIVE-VAT_ID`
           text = `The tax representative has no VAT identifier.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_57.

    IF ms_invoice-delivery-address IS NOT INITIAL AND ms_invoice-delivery-address-country IS INITIAL.
      add( rule = `BR-57` term = `BT-80` path = `DELIVERY-ADDRESS-COUNTRY`
           text = `The deliver-to address has no country.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_61.

    IF ms_invoice-payment-means_code <> `30` AND ms_invoice-payment-means_code <> `58`.
      RETURN.
    ENDIF.
    LOOP AT ms_invoice-payment-t_account TRANSPORTING NO FIELDS WHERE id IS NOT INITIAL.
      RETURN.
    ENDLOOP.
    add( rule = `BR-61` term = `BT-84` path = `PAYMENT-T_ACCOUNT`
         text = `A credit transfer is asked for, but no account is given.` ).

  ENDMETHOD.

  METHOD br_62.

    IF ms_invoice-seller-electronic_address-id IS NOT INITIAL AND ms_invoice-seller-electronic_address-scheme IS INITIAL.
      add( rule = `BR-62` term = `BT-34-1` path = `SELLER-ELECTRONIC_ADDRESS-SCHEME`
           text = `The electronic address of the seller has no scheme.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_63.

    IF ms_invoice-buyer-electronic_address-id IS NOT INITIAL AND ms_invoice-buyer-electronic_address-scheme IS INITIAL.
      add( rule = `BR-63` term = `BT-49-1` path = `BUYER-ELECTRONIC_ADDRESS-SCHEME`
           text = `The electronic address of the buyer has no scheme.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_64.

    LOOP AT ms_invoice-t_line INTO DATA(ls_line) WHERE standard_id-id IS NOT INITIAL AND standard_id-scheme IS INITIAL.
      add( rule = `BR-64` term = `BT-157-1` path = |{ line_path( sy-tabix ) }-STANDARD_ID-SCHEME|
           text = |The standard identifier of the item of line { ls_line-id } has no scheme.| ).
    ENDLOOP.

  ENDMETHOD.

  METHOD br_65.

    LOOP AT ms_invoice-t_line INTO DATA(ls_line).
      DATA(lv_line) = sy-tabix.
      LOOP AT ls_line-t_classification INTO DATA(ls_class) WHERE id IS NOT INITIAL AND scheme IS INITIAL.
        add( rule = `BR-65` term = `BT-158-1` path = |{ line_path( lv_line ) }-T_CLASSIFICATION[{ sy-tabix }]-SCHEME|
             text = |A classification of the item of line { ls_line-id } has no scheme.| ).
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
