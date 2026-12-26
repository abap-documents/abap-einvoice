"! <p class="shorttext synchronized">einvoice - the rules of XRechnung</p>
"! The rules XRechnung 3.0 adds to EN 16931: BR-DE-*, the rules of Peppol it takes over
"! (PEPPOL-EN16931-R*) and BR-DE-TMP-32. Checked on the model, as errors or as warnings
"! as XRechnung grades them. One method per rule, named after it; code and texts are
"! this repository's own. Rules that only the XML can break, and the rules of the
"! extension and of the CVD of XRechnung, are not here - AGENTS.md lists them.
CLASS zabapdoc_cl_adoc_einv_rule_de DEFINITION
  PUBLIC
  FINAL
  CREATE PRIVATE.

  PUBLIC SECTION.

    "! The specification identifier (BT-24) of XRechnung 3.0
    CONSTANTS specification_id TYPE string VALUE `urn:cen.eu:en16931:2017#compliant#urn:xeinkauf.de:kosit:xrechnung_3.0`.

    "! The rules of XRechnung the invoice breaks
    "! @parameter invoice | the invoice
    "! @parameter result  | one finding per rule and place, an error or a warning
    CLASS-METHODS check
      IMPORTING
        invoice       TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice
      RETURNING
        VALUE(result) TYPE zabapdoc_cl_adoc_einv=>ty_t_finding.

  PROTECTED SECTION.

  PRIVATE SECTION.

    DATA ms_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA mt_finding TYPE zabapdoc_cl_adoc_einv=>ty_t_finding.

    "! A finding; a warning when warning = abap_true
    METHODS add
      IMPORTING
        rule    TYPE string
        term    TYPE string
        path    TYPE string
        text    TYPE string
        warning TYPE abap_bool DEFAULT abap_false.

    "! True when an amount differs from another by more than the slack of XRechnung
    "! (0.02, for HUF 0.5)
    METHODS beyond_slack
      IMPORTING
        val           TYPE numeric
        expected      TYPE numeric
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! True when the line is a discount line as BR-DE-18 asks for it:
    "! #SKONTO#TAGE=n#PROZENT=n.nn# with an optional BASISBETRAG=n.nn# before the end
    CLASS-METHODS is_skonto
      IMPORTING
        line          TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! True when the text is digits, a dot and two digits, with a minus in front if allowed
    CLASS-METHODS is_amount
      IMPORTING
        val           TYPE string
        signed        TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! True when the address has one @, something without blanks in front of it and a
    "! domain of at least two parts behind it
    CLASS-METHODS is_email
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! An invoice has payment instructions (BG-16)
    METHODS br_de_1.
    "! The seller has a contact (BG-6)
    METHODS br_de_2.
    "! The seller's address has a city (BT-37)
    METHODS br_de_3.
    "! The seller's address has a post code (BT-38)
    METHODS br_de_4.
    "! The seller's contact has a contact point (BT-41)
    METHODS br_de_5.
    "! The seller's contact has a telephone number (BT-42)
    METHODS br_de_6.
    "! The seller's contact has an e-mail address (BT-43)
    METHODS br_de_7.
    "! The buyer's address has a city (BT-52)
    METHODS br_de_8.
    "! The buyer's address has a post code (BT-53)
    METHODS br_de_9.
    "! A deliver-to address (BG-15) has a city (BT-77)
    METHODS br_de_10.
    "! A deliver-to address (BG-15) has a post code (BT-78)
    METHODS br_de_11.
    "! An invoice has a buyer reference (BT-10)
    METHODS br_de_15.
    "! With a VAT category S, Z, E, AE, K, G, L or M the seller has a VAT identifier
    "! (BT-31), a tax registration identifier (BT-32) or a tax representative (BG-11)
    METHODS br_de_16.
    "! The type code (BT-3) should be 326, 380, 384, 389, 381, 875, 876 or 877 - a warning
    METHODS br_de_17.
    "! A line of the payment terms (BT-20) that starts with # is a discount line of the
    "! form XRechnung gives, and the terms end with a line feed behind it
    METHODS br_de_18.
    "! With the payment means 58 the account (BT-84) should be a correct IBAN - a warning
    METHODS br_de_19.
    "! With the payment means 59 the debited account (BT-91) should be a correct IBAN - a
    "! warning
    METHODS br_de_20.
    "! The specification identifier (BT-24) should be that of XRechnung - a warning
    METHODS br_de_21.
    "! The file names of the attached documents (BT-125-2) differ from each other
    METHODS br_de_22.
    "! With the payment means 30 or 58 there is a credit transfer (BG-17)
    METHODS br_de_23_a.
    "! With the payment means 30 or 58 there is no card (BG-18) and no direct debit (BG-19)
    METHODS br_de_23_b.
    "! With the payment means 48, 54 or 55 there is a card (BG-18)
    METHODS br_de_24_a.
    "! With the payment means 48, 54 or 55 there is no credit transfer (BG-17) and no
    "! direct debit (BG-19)
    METHODS br_de_24_b.
    "! With the payment means 59 there is a direct debit (BG-19)
    METHODS br_de_25_a.
    "! With the payment means 59 there is no credit transfer (BG-17) and no card (BG-18)
    METHODS br_de_25_b.
    "! A corrected invoice (384) should refer to a preceding invoice (BG-3) - a warning
    METHODS br_de_26.
    "! The seller's telephone number (BT-42) should have at least three digits - a warning
    METHODS br_de_27.
    "! The seller's e-mail address (BT-43) should be one - a warning
    METHODS br_de_28.
    "! A direct debit (BG-19) has the bank assigned creditor identifier (BT-90)
    METHODS br_de_30.
    "! A direct debit (BG-19) has the debited account (BT-91)
    METHODS br_de_31.
    "! An invoice should give a delivery date (BT-72), an invoicing period (BG-14) or a
    "! period on every line (BG-26) - information in XRechnung, a warning here
    METHODS br_de_tmp_32.
    "! An external document location (BT-124) is an absolute URL
    METHODS br_tmp_2.
    "! An invoice has a business process (BT-23)
    METHODS peppol_en16931_r001.
    "! A VAT accounting currency (BT-6) differs from the invoice currency (BT-5)
    METHODS peppol_en16931_r005.
    "! The buyer has an electronic address (BT-49)
    METHODS peppol_en16931_r010.
    "! The seller has an electronic address (BT-34)
    METHODS peppol_en16931_r020.
    "! An allowance or a charge with base and percentage has the amount they give
    METHODS peppol_en16931_r040.
    "! An allowance or a charge with a percentage has a base amount
    METHODS peppol_en16931_r041.
    "! An allowance or a charge with a base amount has a percentage
    METHODS peppol_en16931_r042.
    "! With a gross price (BT-148) the net price (BT-146) is the gross price less the
    "! discount (BT-147)
    METHODS peppol_en16931_r046.
    "! The VAT total (BT-110) and the VAT total in the accounting currency (BT-111) have
    "! the same sign
    METHODS peppol_en16931_r055.
    "! A direct debit (payment means 59) has a mandate reference (BT-89)
    METHODS peppol_en16931_r061.
    "! The period of a line (BG-26) does not start before the invoicing period (BG-14)
    METHODS peppol_en16931_r110.
    "! The period of a line (BG-26) does not end after the invoicing period (BG-14)
    METHODS peppol_en16931_r111.
    "! The net amount of a line (BT-131) is quantity times net price over the base quantity,
    "! plus charges, less allowances - a warning
    METHODS peppol_en16931_r120.
    "! A price base quantity (BT-149) is greater than zero
    METHODS peppol_en16931_r121.
    "! The unit of the price base quantity (BT-150) is that of the quantity (BT-130)
    METHODS peppol_en16931_r130.

ENDCLASS.


CLASS zabapdoc_cl_adoc_einv_rule_de IMPLEMENTATION.

  METHOD check.

    DATA lo_rule TYPE REF TO zabapdoc_cl_adoc_einv_rule_de.
    CREATE OBJECT lo_rule TYPE zabapdoc_cl_adoc_einv_rule_de.
    lo_rule->ms_invoice = invoice.

    lo_rule->br_de_1( ).
    lo_rule->br_de_2( ).
    lo_rule->br_de_3( ).
    lo_rule->br_de_4( ).
    lo_rule->br_de_5( ).
    lo_rule->br_de_6( ).
    lo_rule->br_de_7( ).
    lo_rule->br_de_8( ).
    lo_rule->br_de_9( ).
    lo_rule->br_de_10( ).
    lo_rule->br_de_11( ).
    lo_rule->br_de_15( ).
    lo_rule->br_de_16( ).
    lo_rule->br_de_17( ).
    lo_rule->br_de_18( ).
    lo_rule->br_de_19( ).
    lo_rule->br_de_20( ).
    lo_rule->br_de_21( ).
    lo_rule->br_de_22( ).
    lo_rule->br_de_23_a( ).
    lo_rule->br_de_23_b( ).
    lo_rule->br_de_24_a( ).
    lo_rule->br_de_24_b( ).
    lo_rule->br_de_25_a( ).
    lo_rule->br_de_25_b( ).
    lo_rule->br_de_26( ).
    lo_rule->br_de_27( ).
    lo_rule->br_de_28( ).
    lo_rule->br_de_30( ).
    lo_rule->br_de_31( ).
    lo_rule->br_de_tmp_32( ).
    lo_rule->br_tmp_2( ).
    lo_rule->peppol_en16931_r001( ).
    lo_rule->peppol_en16931_r005( ).
    lo_rule->peppol_en16931_r010( ).
    lo_rule->peppol_en16931_r020( ).
    lo_rule->peppol_en16931_r040( ).
    lo_rule->peppol_en16931_r041( ).
    lo_rule->peppol_en16931_r042( ).
    lo_rule->peppol_en16931_r046( ).
    lo_rule->peppol_en16931_r055( ).
    lo_rule->peppol_en16931_r061( ).
    lo_rule->peppol_en16931_r110( ).
    lo_rule->peppol_en16931_r111( ).
    lo_rule->peppol_en16931_r120( ).
    lo_rule->peppol_en16931_r121( ).
    lo_rule->peppol_en16931_r130( ).

    result = lo_rule->mt_finding.

  ENDMETHOD.

  METHOD add.

    DATA temp43 TYPE zabapdoc_cl_adoc_einv=>ty_s_finding.
    DATA temp9 TYPE zabapdoc_cl_adoc_einv=>ty_s_finding-severity.
    CLEAR temp43.
    temp43-rule = rule.
    IF warning = abap_true.
      temp9 = zabapdoc_cl_adoc_einv=>severity-warning.
    ELSE.
      temp9 = zabapdoc_cl_adoc_einv=>severity-error.
    ENDIF.
    temp43-severity = temp9.
    temp43-term = term.
    temp43-path = path.
    temp43-text = text.
    INSERT temp43 INTO TABLE mt_finding.

  ENDMETHOD.

  METHOD beyond_slack.

    TYPES ty_exact TYPE p LENGTH 16 DECIMALS 10.

    DATA temp44 TYPE ty_exact.
    DATA lv_slack LIKE temp44.
    DATA temp45 TYPE ty_exact.
    DATA lv_difference LIKE temp45.
    DATA temp2 TYPE xsdboolean.
    IF ms_invoice-currency = `HUF`.
      temp44 = `0.5`.
    ELSE.
      temp44 = `0.02`.
    ENDIF.
    lv_slack = temp44.
    temp45 = val - expected.
    lv_difference = temp45.
    temp2 = boolc( abs( lv_difference ) > lv_slack ).
    result = temp2.

  ENDMETHOD.

  METHOD is_amount.

    DATA lv_val LIKE val.
    DATA lv_length TYPE i.
    DATA temp3 TYPE xsdboolean.
    lv_val = val.
    IF signed = abap_true AND strlen( lv_val ) > 1 AND lv_val(1) = `-`.
      lv_val = substring( val = lv_val off = 1 ).
    ENDIF.
    lv_length = strlen( lv_val ).
    temp3 = boolc( lv_length >= 4
AND substring( val = lv_val off = lv_length - 3 len = 1 ) = `.`
AND substring( val = lv_val len = lv_length - 3 ) CO `0123456789`
AND substring( val = lv_val off = lv_length - 2 ) CO `0123456789` ).
    result = temp3.

  ENDMETHOD.

  METHOD is_skonto.

    TYPES temp7 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_part TYPE temp7.
    FIELD-SYMBOLS <temp46> LIKE LINE OF lt_part.
    DATA temp47 LIKE sy-tabix.
    FIELD-SYMBOLS <temp10> LIKE LINE OF lt_part.
    DATA temp11 LIKE sy-tabix.
    DATA lv_days LIKE LINE OF lt_part.
    FIELD-SYMBOLS <temp12> LIKE LINE OF lt_part.
    DATA temp13 LIKE sy-tabix.
    DATA lv_percent LIKE LINE OF lt_part.
    FIELD-SYMBOLS <temp14> LIKE LINE OF lt_part.
    DATA temp15 LIKE sy-tabix.
      DATA lv_base LIKE LINE OF lt_part.
      FIELD-SYMBOLS <temp16> LIKE LINE OF lt_part.
      DATA temp17 LIKE sy-tabix.
    SPLIT condense( line ) AT `#` INTO TABLE lt_part.
    " #A#B#C# splits into the empty text, A, B, C - the # at the end leaves no part
    IF lines( lt_part ) <> 4 AND lines( lt_part ) <> 5.
      RETURN.
    ENDIF.
    temp47 = sy-tabix.
    READ TABLE lt_part INDEX 1 ASSIGNING <temp46>.
    sy-tabix = temp47.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    IF NOT ( <temp46> IS NOT INITIAL ).
      temp11 = sy-tabix.
      READ TABLE lt_part INDEX 2 ASSIGNING <temp10>.
      sy-tabix = temp11.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
    ENDIF.
    IF <temp46> IS NOT INITIAL OR <temp10> <> `SKONTO`.
      RETURN.
    ENDIF.
    IF substring( val = line off = strlen( line ) - 1 ) <> `#`.
      RETURN.
    ENDIF.
    temp13 = sy-tabix.
    READ TABLE lt_part INDEX 3 ASSIGNING <temp12>.
    sy-tabix = temp13.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    lv_days = <temp12>.
    IF strlen( lv_days ) < 6 OR lv_days(5) <> `TAGE=` OR substring( val = lv_days off = 5 ) NA `0123456789`
       OR substring( val = lv_days off = 5 ) CN `0123456789`.
      RETURN.
    ENDIF.
    temp15 = sy-tabix.
    READ TABLE lt_part INDEX 4 ASSIGNING <temp14>.
    sy-tabix = temp15.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    lv_percent = <temp14>.
    IF strlen( lv_percent ) < 9 OR lv_percent(8) <> `PROZENT=`
       OR is_amount( substring( val = lv_percent off = 8 ) ) = abap_false.
      RETURN.
    ENDIF.
    IF lines( lt_part ) = 5.
      temp17 = sy-tabix.
      READ TABLE lt_part INDEX 5 ASSIGNING <temp16>.
      sy-tabix = temp17.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_base = <temp16>.
      IF strlen( lv_base ) < 13 OR lv_base(12) <> `BASISBETRAG=`
         OR is_amount( val = substring( val = lv_base off = 12 ) signed = abap_true ) = abap_false.
        RETURN.
      ENDIF.
    ENDIF.
    result = abap_true.

  ENDMETHOD.

  METHOD is_email.
    TYPES temp8 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_part TYPE temp8.
    FIELD-SYMBOLS <temp48> LIKE LINE OF lt_part.
    DATA temp49 LIKE sy-tabix.
    DATA lv_domain LIKE LINE OF lt_part.
    FIELD-SYMBOLS <temp18> LIKE LINE OF lt_part.
    DATA temp19 LIKE sy-tabix.
    TYPES temp9 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_label TYPE temp9.
    DATA temp50 LIKE sy-subrc.

    IF val CA ` ` OR val IS INITIAL.
      RETURN.
    ENDIF.
    SPLIT val AT `@` INTO TABLE lt_part.
    IF NOT ( lines( lt_part ) <> 2 ).
      temp49 = sy-tabix.
      READ TABLE lt_part INDEX 1 ASSIGNING <temp48>.
      sy-tabix = temp49.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
    ENDIF.
    IF lines( lt_part ) <> 2 OR <temp48> IS INITIAL OR substring( val = val off = strlen( val ) - 1 ) = `@`.
      RETURN.
    ENDIF.
    temp19 = sy-tabix.
    READ TABLE lt_part INDEX 2 ASSIGNING <temp18>.
    sy-tabix = temp19.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    lv_domain = <temp18>.
    IF strlen( lv_domain ) < 3 OR lv_domain(1) = `.` OR substring( val = lv_domain off = strlen( lv_domain ) - 1 ) = `.`.
      RETURN.
    ENDIF.
    SPLIT lv_domain AT `.` INTO TABLE lt_label.
    IF NOT ( lines( lt_label ) < 2 ).
      READ TABLE lt_label WITH KEY table_line = `` TRANSPORTING NO FIELDS.
      temp50 = sy-subrc.
    ENDIF.
    IF lines( lt_label ) < 2 OR temp50 = 0.
      RETURN.
    ENDIF.
    result = abap_true.

  ENDMETHOD.

  METHOD br_de_1.

    IF ms_invoice-payment-means_code IS INITIAL.
      add( rule = `BR-DE-1` term = `BG-16` path = `PAYMENT-MEANS_CODE` text = `The invoice has no payment instructions.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_de_2.

    IF ms_invoice-seller-contact IS INITIAL.
      add( rule = `BR-DE-2` term = `BG-6` path = `SELLER-CONTACT` text = `The seller has no contact.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_de_3.

    IF ms_invoice-seller-address-city IS INITIAL.
      add( rule = `BR-DE-3` term = `BT-37` path = `SELLER-ADDRESS-CITY` text = `The seller's address has no city.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_de_4.

    IF ms_invoice-seller-address-post_code IS INITIAL.
      add( rule = `BR-DE-4` term = `BT-38` path = `SELLER-ADDRESS-POST_CODE`
           text = `The seller's address has no post code.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_de_5.

    IF ms_invoice-seller-contact-name IS INITIAL.
      add( rule = `BR-DE-5` term = `BT-41` path = `SELLER-CONTACT-NAME`
           text = `The seller's contact names no contact point.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_de_6.

    IF ms_invoice-seller-contact-phone IS INITIAL.
      add( rule = `BR-DE-6` term = `BT-42` path = `SELLER-CONTACT-PHONE`
           text = `The seller's contact has no telephone number.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_de_7.

    IF ms_invoice-seller-contact-email IS INITIAL.
      add( rule = `BR-DE-7` term = `BT-43` path = `SELLER-CONTACT-EMAIL`
           text = `The seller's contact has no e-mail address.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_de_8.

    IF ms_invoice-buyer-address-city IS INITIAL.
      add( rule = `BR-DE-8` term = `BT-52` path = `BUYER-ADDRESS-CITY` text = `The buyer's address has no city.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_de_9.

    IF ms_invoice-buyer-address-post_code IS INITIAL.
      add( rule = `BR-DE-9` term = `BT-53` path = `BUYER-ADDRESS-POST_CODE`
           text = `The buyer's address has no post code.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_de_10.

    IF ms_invoice-delivery-address IS NOT INITIAL AND ms_invoice-delivery-address-city IS INITIAL.
      add( rule = `BR-DE-10` term = `BT-77` path = `DELIVERY-ADDRESS-CITY`
           text = `The deliver-to address has no city.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_de_11.

    IF ms_invoice-delivery-address IS NOT INITIAL AND ms_invoice-delivery-address-post_code IS INITIAL.
      add( rule = `BR-DE-11` term = `BT-78` path = `DELIVERY-ADDRESS-POST_CODE`
           text = `The deliver-to address has no post code.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_de_15.

    IF ms_invoice-buyer_reference IS INITIAL.
      add( rule = `BR-DE-15` term = `BT-10` path = `BUYER_REFERENCE` text = `The invoice has no buyer reference.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_de_16.

    DATA temp51 TYPE string_table.
    DATA lt_category LIKE temp51.
    DATA lv_used LIKE abap_false.
    DATA lv_category LIKE LINE OF lt_category.
      DATA temp53 LIKE sy-subrc.
      DATA temp20 LIKE sy-subrc.
      DATA temp21 LIKE sy-subrc.
    CLEAR temp51.
    INSERT `S` INTO TABLE temp51.
    INSERT `Z` INTO TABLE temp51.
    INSERT `E` INTO TABLE temp51.
    INSERT `AE` INTO TABLE temp51.
    INSERT `K` INTO TABLE temp51.
    INSERT `G` INTO TABLE temp51.
    INSERT `L` INTO TABLE temp51.
    INSERT `M` INTO TABLE temp51.
    lt_category = temp51.
    lv_used = abap_false.
    LOOP AT lt_category INTO lv_category.
      READ TABLE ms_invoice-t_line WITH KEY vat_category = lv_category TRANSPORTING NO FIELDS.
      temp53 = sy-subrc.
      IF NOT ( temp53 = 0 ).
        temp21 = sy-subrc.
        READ TABLE ms_invoice-t_allowance_charge WITH KEY vat_category = lv_category TRANSPORTING NO FIELDS.
        temp20 = sy-subrc.
        sy-subrc = temp21.
      ENDIF.
      IF    temp53 = 0
         OR temp20 = 0.
        lv_used = abap_true.
      ENDIF.
    ENDLOOP.
    IF     lv_used = abap_true
       AND ms_invoice-seller-vat_id IS INITIAL AND ms_invoice-seller-tax_id IS INITIAL
       AND ms_invoice-tax_representative IS INITIAL.
      add( rule = `BR-DE-16` term = `BT-31` path = `SELLER-VAT_ID`
           text = `The VAT categories of the invoice ask for a VAT or tax identifier of the seller, or a tax representative.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_de_17.

    DATA lv_code LIKE ms_invoice-type_code.
    lv_code = ms_invoice-type_code.
    IF     lv_code <> `326` AND lv_code <> `380` AND lv_code <> `384` AND lv_code <> `389`
       AND lv_code <> `381` AND lv_code <> `875` AND lv_code <> `876` AND lv_code <> `877`.
      add( rule = `BR-DE-17` term = `BT-3` path = `TYPE_CODE` warning = abap_true
           text = |The type code { lv_code } is not one XRechnung expects.| ).
    ENDIF.

  ENDMETHOD.

  METHOD br_de_18.

    DATA lv_skonto LIKE abap_false.
    TYPES temp10 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_line TYPE temp10.
    DATA lv_line LIKE LINE OF lt_line.
      DATA lv_text TYPE string.
    DATA lv_terms LIKE ms_invoice-payment-terms.
    lv_skonto = abap_false.
    SPLIT ms_invoice-payment-terms AT |\n| INTO TABLE lt_line.
    LOOP AT lt_line INTO lv_line.
      lv_text = condense( replace( val = lv_line sub = |\r| with = `` occ = 0 ) ).
      IF lv_text IS INITIAL OR lv_text(1) <> `#`.
        CONTINUE.
      ENDIF.
      lv_skonto = abap_true.
      IF is_skonto( lv_text ) = abap_false.
        add( rule = `BR-DE-18` term = `BT-20` path = `PAYMENT-TERMS`
             text = |The discount line { lv_text } is not of the form XRechnung gives.| ).
      ENDIF.
    ENDLOOP.
    lv_terms = ms_invoice-payment-terms.
    IF lv_skonto = abap_true AND substring( val = lv_terms off = strlen( lv_terms ) - 1 ) <> |\n|.
      add( rule = `BR-DE-18` term = `BT-20` path = `PAYMENT-TERMS`
           text = `The payment terms with a discount line do not end with a line feed.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_de_19.
    DATA ls_account LIKE LINE OF ms_invoice-payment-t_account.

    IF ms_invoice-payment-means_code <> `58`.
      RETURN.
    ENDIF.
    LOOP AT ms_invoice-payment-t_account INTO ls_account.
      IF zabapdoc_cl_adoc_einv_context=>check_is_iban( ls_account-id ) = abap_false.
        add( rule = `BR-DE-19` term = `BT-84` path = |PAYMENT-T_ACCOUNT[{ sy-tabix }]-ID| warning = abap_true
             text = |The account { ls_account-id } is not a correct IBAN.| ).
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD br_de_20.

    IF     ms_invoice-payment-means_code = `59`
       AND zabapdoc_cl_adoc_einv_context=>check_is_iban( ms_invoice-payment-mandate-debited_account ) = abap_false.
      add( rule = `BR-DE-20` term = `BT-91` path = `PAYMENT-MANDATE-DEBITED_ACCOUNT` warning = abap_true
           text = |The debited account { ms_invoice-payment-mandate-debited_account } is not a correct IBAN.| ).
    ENDIF.

  ENDMETHOD.

  METHOD br_de_21.

    IF ms_invoice-specification_id <> specification_id.
      add( rule = `BR-DE-21` term = `BT-24` path = `SPECIFICATION_ID` warning = abap_true
           text = `The specification identifier is not that of XRechnung.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_de_22.

    TYPES temp11 TYPE SORTED TABLE OF string WITH UNIQUE KEY table_line.
DATA lt_name TYPE temp11.

    DATA ls_attachment LIKE LINE OF ms_invoice-t_attachment.
      DATA lv_index LIKE sy-tabix.
    LOOP AT ms_invoice-t_attachment INTO ls_attachment WHERE filename IS NOT INITIAL.
      " the row of the attachment - INSERT sets sy-tabix to a row of lt_name
      lv_index = sy-tabix.
      INSERT ls_attachment-filename INTO TABLE lt_name.
      IF sy-subrc <> 0.
        add( rule = `BR-DE-22` term = `BT-125-2` path = |T_ATTACHMENT[{ lv_index }]-FILENAME|
             text = |The file name { ls_attachment-filename } is used twice.| ).
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD br_de_23_a.

    IF ( ms_invoice-payment-means_code = `30` OR ms_invoice-payment-means_code = `58` )
       AND ms_invoice-payment-t_account IS INITIAL.
      add( rule = `BR-DE-23-a` term = `BG-17` path = `PAYMENT-T_ACCOUNT`
           text = `A credit transfer is asked for, but no account is given.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_de_23_b.

    IF     ( ms_invoice-payment-means_code = `30` OR ms_invoice-payment-means_code = `58` )
       AND ( ms_invoice-payment-card IS NOT INITIAL OR ms_invoice-payment-mandate-id IS NOT INITIAL
             OR ms_invoice-payment-mandate-debited_account IS NOT INITIAL ).
      add( rule = `BR-DE-23-b` term = `BG-18` path = `PAYMENT`
           text = `A credit transfer is asked for, but a card or a direct debit is given as well.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_de_24_a.

    DATA lv_code LIKE ms_invoice-payment-means_code.
    lv_code = ms_invoice-payment-means_code.
    IF ( lv_code = `48` OR lv_code = `54` OR lv_code = `55` ) AND ms_invoice-payment-card IS INITIAL.
      add( rule = `BR-DE-24-a` term = `BG-18` path = `PAYMENT-CARD`
           text = `A card payment is asked for, but no card is given.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_de_24_b.

    DATA lv_code LIKE ms_invoice-payment-means_code.
    lv_code = ms_invoice-payment-means_code.
    IF     ( lv_code = `48` OR lv_code = `54` OR lv_code = `55` )
       AND ( ms_invoice-payment-t_account IS NOT INITIAL OR ms_invoice-payment-mandate-id IS NOT INITIAL
             OR ms_invoice-payment-mandate-debited_account IS NOT INITIAL ).
      add( rule = `BR-DE-24-b` term = `BG-17` path = `PAYMENT`
           text = `A card payment is asked for, but a credit transfer or a direct debit is given as well.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_de_25_a.

    IF     ms_invoice-payment-means_code = `59`
       AND ms_invoice-payment-mandate-id IS INITIAL AND ms_invoice-payment-mandate-debited_account IS INITIAL.
      add( rule = `BR-DE-25-a` term = `BG-19` path = `PAYMENT-MANDATE`
           text = `A direct debit is asked for, but none is given.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_de_25_b.

    IF     ms_invoice-payment-means_code = `59`
       AND ( ms_invoice-payment-t_account IS NOT INITIAL OR ms_invoice-payment-card IS NOT INITIAL ).
      add( rule = `BR-DE-25-b` term = `BG-17` path = `PAYMENT`
           text = `A direct debit is asked for, but a credit transfer or a card is given as well.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_de_26.

    IF ms_invoice-type_code = `384` AND ms_invoice-t_preceding IS INITIAL.
      add( rule = `BR-DE-26` term = `BG-3` path = `T_PRECEDING` warning = abap_true
           text = `A corrected invoice does not refer to the invoice it corrects.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_de_27.

    DATA lv_phone LIKE ms_invoice-seller-contact-phone.
    DATA lv_digits TYPE i.
    lv_phone = ms_invoice-seller-contact-phone.
    lv_digits = 0.
    DO strlen( lv_phone ) TIMES.
      IF substring( val = lv_phone off = sy-index - 1 len = 1 ) CO `0123456789`.
        lv_digits = lv_digits + 1.
      ENDIF.
    ENDDO.
    IF lv_phone IS NOT INITIAL AND lv_digits < 3.
      add( rule = `BR-DE-27` term = `BT-42` path = `SELLER-CONTACT-PHONE` warning = abap_true
           text = |The telephone number { lv_phone } has less than three digits.| ).
    ENDIF.

  ENDMETHOD.

  METHOD br_de_28.

    DATA lv_email TYPE string.
    lv_email = condense( ms_invoice-seller-contact-email ).
    IF lv_email IS NOT INITIAL AND is_email( lv_email ) = abap_false.
      add( rule = `BR-DE-28` term = `BT-43` path = `SELLER-CONTACT-EMAIL` warning = abap_true
           text = |{ lv_email } is not an e-mail address.| ).
    ENDIF.

  ENDMETHOD.

  METHOD br_de_30.

    IF ms_invoice-payment-mandate IS NOT INITIAL AND ms_invoice-payment-mandate-creditor_id IS INITIAL.
      add( rule = `BR-DE-30` term = `BT-90` path = `PAYMENT-MANDATE-CREDITOR_ID`
           text = `The direct debit has no creditor identifier.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_de_31.

    IF ms_invoice-payment-mandate IS NOT INITIAL AND ms_invoice-payment-mandate-debited_account IS INITIAL.
      add( rule = `BR-DE-31` term = `BT-91` path = `PAYMENT-MANDATE-DEBITED_ACCOUNT`
           text = `The direct debit has no debited account.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_de_tmp_32.

    IF ms_invoice-delivery-date IS NOT INITIAL OR ms_invoice-period_start IS NOT INITIAL
       OR ms_invoice-period_end IS NOT INITIAL.
      RETURN.
    ENDIF.
    LOOP AT ms_invoice-t_line TRANSPORTING NO FIELDS WHERE period_start IS INITIAL AND period_end IS INITIAL.
      add( rule = `BR-DE-TMP-32` term = `BT-72` path = `DELIVERY-DATE` warning = abap_true
           text = `The invoice gives neither a delivery date nor an invoicing period nor a period on every line.` ).
      RETURN.
    ENDLOOP.
    IF ms_invoice-t_line IS INITIAL.
      add( rule = `BR-DE-TMP-32` term = `BT-72` path = `DELIVERY-DATE` warning = abap_true
           text = `The invoice gives neither a delivery date nor an invoicing period.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_tmp_2.

    DATA ls_attachment LIKE LINE OF ms_invoice-t_attachment.
      DATA lv_colon TYPE i.
      DATA temp54 TYPE string.
      DATA lv_scheme LIKE temp54.
    LOOP AT ms_invoice-t_attachment INTO ls_attachment WHERE uri IS NOT INITIAL.
      " a scheme of a letter and at least one more letter, digit, +, . or -, then a colon
      lv_colon = find( val = ls_attachment-uri sub = `:` ).
      IF lv_colon > 0.
        temp54 = substring( val = ls_attachment-uri len = lv_colon ).
      ELSE.
        CLEAR temp54.
      ENDIF.
      lv_scheme = temp54.
      IF    strlen( lv_scheme ) < 2
         OR to_upper( lv_scheme(1) ) NA `ABCDEFGHIJKLMNOPQRSTUVWXYZ`
         OR to_upper( lv_scheme ) CN `ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789+.-`.
        add( rule = `BR-TMP-2` term = `BT-124` path = |T_ATTACHMENT[{ sy-tabix }]-URI|
             text = |{ ls_attachment-uri } is not an absolute URL.| ).
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD peppol_en16931_r001.

    IF ms_invoice-business_process IS INITIAL.
      add( rule = `PEPPOL-EN16931-R001` term = `BT-23` path = `BUSINESS_PROCESS`
           text = `The invoice has no business process.` ).
    ENDIF.

  ENDMETHOD.

  METHOD peppol_en16931_r005.

    IF ms_invoice-tax_currency IS NOT INITIAL AND ms_invoice-tax_currency = ms_invoice-currency.
      add( rule = `PEPPOL-EN16931-R005` term = `BT-6` path = `TAX_CURRENCY`
           text = `The VAT accounting currency is the invoice currency; it is given only when it differs.` ).
    ENDIF.

  ENDMETHOD.

  METHOD peppol_en16931_r010.

    IF ms_invoice-buyer-electronic_address-id IS INITIAL.
      add( rule = `PEPPOL-EN16931-R010` term = `BT-49` path = `BUYER-ELECTRONIC_ADDRESS-ID`
           text = `The buyer has no electronic address.` ).
    ENDIF.

  ENDMETHOD.

  METHOD peppol_en16931_r020.

    IF ms_invoice-seller-electronic_address-id IS INITIAL.
      add( rule = `PEPPOL-EN16931-R020` term = `BT-34` path = `SELLER-ELECTRONIC_ADDRESS-ID`
           text = `The seller has no electronic address.` ).
    ENDIF.

  ENDMETHOD.

  METHOD peppol_en16931_r040.

    TYPES ty_exact TYPE p LENGTH 16 DECIMALS 10.

    DATA ls_charge LIKE LINE OF ms_invoice-t_allowance_charge.
      DATA temp55 TYPE ty_exact.
    DATA ls_line LIKE LINE OF ms_invoice-t_line.
      DATA lv_line LIKE sy-tabix.
      DATA ls_line_charge LIKE LINE OF ls_line-t_allowance_charge.
        DATA temp56 TYPE ty_exact.
    LOOP AT ms_invoice-t_allowance_charge INTO ls_charge WHERE base_amount IS NOT INITIAL AND percent IS NOT INITIAL.
      temp55 = ls_charge-base_amount * ls_charge-percent / 100.
      IF beyond_slack( val      = ls_charge-amount
                       expected = temp55 ) = abap_true.
        add( rule = `PEPPOL-EN16931-R040` term = `BT-92` path = |T_ALLOWANCE_CHARGE[{ sy-tabix }]-AMOUNT|
             text = |The amount { ls_charge-amount } is not the base amount times the percentage.| ).
      ENDIF.
    ENDLOOP.
    LOOP AT ms_invoice-t_line INTO ls_line.
      lv_line = sy-tabix.
      LOOP AT ls_line-t_allowance_charge INTO ls_line_charge
           WHERE base_amount IS NOT INITIAL AND percent IS NOT INITIAL.
        temp56 = ls_line_charge-base_amount * ls_line_charge-percent / 100.
        IF beyond_slack( val      = ls_line_charge-amount
                         expected = temp56 ) = abap_true.
          add( rule = `PEPPOL-EN16931-R040` term = `BT-136`
               path = |T_LINE[{ lv_line }]-T_ALLOWANCE_CHARGE[{ sy-tabix }]-AMOUNT|
               text = |The amount { ls_line_charge-amount } is not the base amount times the percentage.| ).
        ENDIF.
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

  METHOD peppol_en16931_r041.
    DATA ls_line LIKE LINE OF ms_invoice-t_line.
      DATA lv_line LIKE sy-tabix.

    LOOP AT ms_invoice-t_allowance_charge TRANSPORTING NO FIELDS WHERE percent IS NOT INITIAL AND base_amount IS INITIAL.
      add( rule = `PEPPOL-EN16931-R041` term = `BT-93` path = |T_ALLOWANCE_CHARGE[{ sy-tabix }]-BASE_AMOUNT|
           text = `An allowance or a charge has a percentage, but no base amount.` ).
    ENDLOOP.
    LOOP AT ms_invoice-t_line INTO ls_line.
      lv_line = sy-tabix.
      LOOP AT ls_line-t_allowance_charge TRANSPORTING NO FIELDS WHERE percent IS NOT INITIAL AND base_amount IS INITIAL.
        add( rule = `PEPPOL-EN16931-R041` term = `BT-137`
             path = |T_LINE[{ lv_line }]-T_ALLOWANCE_CHARGE[{ sy-tabix }]-BASE_AMOUNT|
             text = `An allowance or a charge of a line has a percentage, but no base amount.` ).
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

  METHOD peppol_en16931_r042.
    DATA ls_line LIKE LINE OF ms_invoice-t_line.
      DATA lv_line LIKE sy-tabix.

    LOOP AT ms_invoice-t_allowance_charge TRANSPORTING NO FIELDS WHERE base_amount IS NOT INITIAL AND percent IS INITIAL.
      add( rule = `PEPPOL-EN16931-R042` term = `BT-94` path = |T_ALLOWANCE_CHARGE[{ sy-tabix }]-PERCENT|
           text = `An allowance or a charge has a base amount, but no percentage.` ).
    ENDLOOP.
    LOOP AT ms_invoice-t_line INTO ls_line.
      lv_line = sy-tabix.
      LOOP AT ls_line-t_allowance_charge TRANSPORTING NO FIELDS WHERE base_amount IS NOT INITIAL AND percent IS INITIAL.
        add( rule = `PEPPOL-EN16931-R042` term = `BT-138`
             path = |T_LINE[{ lv_line }]-T_ALLOWANCE_CHARGE[{ sy-tabix }]-PERCENT|
             text = `An allowance or a charge of a line has a base amount, but no percentage.` ).
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

  METHOD peppol_en16931_r046.

    DATA ls_line LIKE LINE OF ms_invoice-t_line.
    LOOP AT ms_invoice-t_line INTO ls_line WHERE gross_price IS NOT INITIAL.
      IF ls_line-gross_price - ls_line-price_discount <> ls_line-net_price.
        add( rule = `PEPPOL-EN16931-R046` term = `BT-146` path = |T_LINE[{ sy-tabix }]-NET_PRICE|
             text = |The net price of line { ls_line-id } is not the gross price less the discount.| ).
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD peppol_en16931_r055.

    DATA ls_totals LIKE ms_invoice-totals.
    ls_totals = ms_invoice-totals.
    IF    ( ls_totals-vat_total > 0 AND ls_totals-vat_total_tax_currency < 0 )
       OR ( ls_totals-vat_total < 0 AND ls_totals-vat_total_tax_currency > 0 ).
      add( rule = `PEPPOL-EN16931-R055` term = `BT-111` path = `TOTALS-VAT_TOTAL_TAX_CURRENCY`
           text = `The VAT total and the VAT total in the accounting currency have different signs.` ).
    ENDIF.

  ENDMETHOD.

  METHOD peppol_en16931_r061.

    IF ms_invoice-payment-means_code = `59` AND ms_invoice-payment-mandate-id IS INITIAL.
      add( rule = `PEPPOL-EN16931-R061` term = `BT-89` path = `PAYMENT-MANDATE-ID`
           text = `The direct debit has no mandate reference.` ).
    ENDIF.

  ENDMETHOD.

  METHOD peppol_en16931_r110.
    DATA ls_line LIKE LINE OF ms_invoice-t_line.

    IF ms_invoice-period_start IS INITIAL.
      RETURN.
    ENDIF.
    LOOP AT ms_invoice-t_line INTO ls_line WHERE period_start IS NOT INITIAL.
      IF ls_line-period_start < ms_invoice-period_start.
        add( rule = `PEPPOL-EN16931-R110` term = `BT-134` path = |T_LINE[{ sy-tabix }]-PERIOD_START|
             text = |The period of line { ls_line-id } starts before the invoicing period.| ).
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD peppol_en16931_r111.
    DATA ls_line LIKE LINE OF ms_invoice-t_line.

    IF ms_invoice-period_end IS INITIAL.
      RETURN.
    ENDIF.
    LOOP AT ms_invoice-t_line INTO ls_line WHERE period_end IS NOT INITIAL.
      IF ls_line-period_end > ms_invoice-period_end.
        add( rule = `PEPPOL-EN16931-R111` term = `BT-135` path = |T_LINE[{ sy-tabix }]-PERIOD_END|
             text = |The period of line { ls_line-id } ends after the invoicing period.| ).
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD peppol_en16931_r120.

    TYPES ty_exact TYPE p LENGTH 16 DECIMALS 10.

    DATA ls_line LIKE LINE OF ms_invoice-t_line.
      DATA temp57 TYPE zabapdoc_cl_adoc_einv=>ty_quantity.
      DATA lv_base LIKE temp57.
      DATA temp58 TYPE ty_exact.
      DATA lv_expected LIKE temp58.
      DATA ls_charge LIKE LINE OF ls_line-t_allowance_charge.
        DATA temp59 TYPE ty_exact.
    LOOP AT ms_invoice-t_line INTO ls_line.
      IF ls_line-price_base_quantity IS INITIAL.
        temp57 = 1.
      ELSE.
        temp57 = ls_line-price_base_quantity.
      ENDIF.
      lv_base = temp57.
      temp58 = ls_line-quantity * ls_line-net_price / lv_base.
      lv_expected = temp58.
      LOOP AT ls_line-t_allowance_charge INTO ls_charge.
        IF ls_charge-charge = abap_true.
          temp59 = lv_expected + ls_charge-amount.
        ELSE.
          temp59 = lv_expected - ls_charge-amount.
        ENDIF.
        lv_expected = temp59.
      ENDLOOP.
      IF beyond_slack( val = ls_line-net_amount expected = lv_expected ) = abap_true.
        add( rule = `PEPPOL-EN16931-R120` term = `BT-131` path = |T_LINE[{ sy-tabix }]-NET_AMOUNT| warning = abap_true
             text = |The net amount of line { ls_line-id } is not quantity times price plus charges less allowances.| ).
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD peppol_en16931_r121.

    DATA ls_line LIKE LINE OF ms_invoice-t_line.
    LOOP AT ms_invoice-t_line INTO ls_line WHERE price_base_quantity < 0.
      add( rule = `PEPPOL-EN16931-R121` term = `BT-149` path = |T_LINE[{ sy-tabix }]-PRICE_BASE_QUANTITY|
           text = |The price base quantity of line { ls_line-id } is not greater than zero.| ).
    ENDLOOP.

  ENDMETHOD.

  METHOD peppol_en16931_r130.

    DATA ls_line LIKE LINE OF ms_invoice-t_line.
    LOOP AT ms_invoice-t_line INTO ls_line WHERE price_base_unit IS NOT INITIAL.
      IF ls_line-price_base_unit <> ls_line-unit.
        add( rule = `PEPPOL-EN16931-R130` term = `BT-150` path = |T_LINE[{ sy-tabix }]-PRICE_BASE_UNIT|
             text = |The unit of the price base quantity of line { ls_line-id } is not that of its quantity.| ).
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
