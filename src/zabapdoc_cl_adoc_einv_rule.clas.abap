"! <p class="shorttext synchronized">einvoice - the business rules of EN 16931</p>
"! The business rules of EN 16931, checked on the model - so they hold for CII and UBL
"! alike. One method per rule, named after it; its ABAP Doc says in one sentence what the
"! rule demands. Code and texts are this repository's own: the rules are written from
"! the standard, the Schematron of CEN is not translated.
"! Rules on the presence of an amount, a quantity, a price or a rate, and on the
"! decimals of an amount, hold by the types of the model - a number of the model is
"! never missing and an amount has 2 decimals. AGENTS.md lists them.
CLASS zabapdoc_cl_adoc_einv_rule DEFINITION
  PUBLIC
  FINAL
  CREATE PRIVATE.

  PUBLIC SECTION.

    "! The rules of EN 16931 the invoice breaks
    "! @parameter invoice | the invoice
    "! @parameter result  | one finding per rule and place that is broken; empty when none is
    CLASS-METHODS check
      IMPORTING
        invoice       TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice
      RETURNING
        VALUE(result) TYPE zabapdoc_cl_adoc_einv=>ty_t_finding.

  PROTECTED SECTION.

  PRIVATE SECTION.

    DATA ms_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA mt_finding TYPE zabapdoc_cl_adoc_einv=>ty_t_finding.

    "! A finding of the severity error, a warning when warning = abap_true
    METHODS add
      IMPORTING
        rule    TYPE string
        term    TYPE string
        path    TYPE string
        text    TYPE string
        warning TYPE abap_bool DEFAULT abap_false.

    "! A tax amount against its taxable amount and rate: an error when it is off by one
    "! unit of the currency or more (the reference validator allows less), a warning when
    "! it is off by less but not the rounded product
    METHODS tax_amount
      IMPORTING
        rule TYPE string
        path TYPE string
        vat  TYPE zabapdoc_cl_adoc_einv=>ty_s_vat.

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
    "! Payment card information (BG-18) has the card's account number (BT-87), and not the
    "! whole one: more than 10 characters are a warning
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

    " ---- the conditions and calculations ----
    "! A VAT point date (BT-7) and a VAT point date code (BT-8) do not come together
    METHODS br_co_03.
    "! Every line has a VAT category (BT-151)
    METHODS br_co_04.
    "! A VAT identifier (BT-31, BT-48, BT-63) starts with the code of a country
    METHODS br_co_09.
    "! The sum of the line net amounts (BT-106) is the sum of BT-131
    METHODS br_co_10.
    "! The sum of the allowances on document level (BT-107) is the sum of BT-92
    METHODS br_co_11.
    "! The sum of the charges on document level (BT-108) is the sum of BT-99
    METHODS br_co_12.
    "! The total without VAT (BT-109) is BT-106 less BT-107 plus BT-108
    METHODS br_co_13.
    "! The VAT total (BT-110) is the sum of the tax amounts of the breakdown (BT-117)
    METHODS br_co_14.
    "! The total with VAT (BT-112) is BT-109 plus BT-110
    METHODS br_co_15.
    "! The amount due (BT-115) is BT-112 less the paid amount (BT-113) plus the rounding (BT-114)
    METHODS br_co_16.
    "! The tax amount of a VAT category (BT-117) is its taxable amount times its rate, rounded
    "! to 2 decimals
    METHODS br_co_17.
    "! An invoice has at least one row of VAT breakdown (BG-23)
    METHODS br_co_18.
    "! An allowance on document level has a reason or a reason code (BT-97, BT-98)
    METHODS br_co_21.
    "! A charge on document level has a reason or a reason code (BT-104, BT-105)
    METHODS br_co_22.
    "! An allowance of a line has a reason or a reason code (BT-139, BT-140)
    METHODS br_co_23.
    "! A charge of a line has a reason or a reason code (BT-144, BT-145)
    METHODS br_co_24.
    "! A positive amount due (BT-115) comes with a due date (BT-9) or payment terms (BT-20) -
    "! a warning: the validation artefacts of CEN, release 1.3.16, do not check it
    METHODS br_co_25.
    "! The seller has an identifier (BT-29), a legal registration identifier (BT-30) or a VAT
    "! identifier (BT-31)
    METHODS br_co_26.

    " ---- the code lists ----
    "! The type code of the invoice (BT-3) is one of UNTDID 1001 for invoices and credit notes
    METHODS br_cl_01.
    "! The currency (BT-5) is one of ISO 4217
    METHODS br_cl_04.
    "! The VAT accounting currency (BT-6) is one of ISO 4217
    METHODS br_cl_05.
    "! The VAT point date code (BT-8) is one of UNTDID 2005 as EN 16931 admits it
    METHODS br_cl_06.
    "! The scheme of an invoiced object (BT-18-1, BT-128-1) is one of UNTDID 1153
    METHODS br_cl_07.
    "! The subject code of a note (BT-21) is one of UNTDID 4451
    METHODS br_cl_08.
    "! The scheme of a party identifier (BT-29-1, BT-46-1, BT-60-1) is one of ISO 6523 ICD
    METHODS br_cl_10.
    "! The scheme of a legal registration identifier (BT-30-1, BT-47-1, BT-61-1) is one of ISO
    "! 6523 ICD
    METHODS br_cl_11.
    "! The scheme of an item classification (BT-158-1) is one of UNTDID 7143
    METHODS br_cl_13.
    "! A country code of an address (BT-40, BT-55, BT-69, BT-80) is one of ISO 3166-1
    METHODS br_cl_14.
    "! The country of origin of an item (BT-159) is one of ISO 3166-1
    METHODS br_cl_15.
    "! The payment means code (BT-81) is one of UNTDID 4461
    METHODS br_cl_16.
    "! The VAT category of an allowance or a charge (BT-95, BT-102) is one of UNTDID 5305 as EN
    "! 16931 admits it
    METHODS br_cl_17.
    "! The VAT category of a line (BT-151) and of the breakdown (BT-118) is one of UNTDID 5305
    "! as EN 16931 admits it
    METHODS br_cl_18.
    "! The reason code of an allowance (BT-98, BT-140) is one of UNTDID 5189
    METHODS br_cl_19.
    "! The reason code of a charge (BT-105, BT-145) is one of UNTDID 7161
    METHODS br_cl_20.
    "! The scheme of a standard item identifier (BT-157-1) is one of ISO 6523 ICD
    METHODS br_cl_21.
    "! A VAT exemption reason code (BT-121) is one of the VATEX list
    METHODS br_cl_22.
    "! A unit of measure (BT-130, BT-150) is one of UN/ECE Recommendation 20 and 21
    METHODS br_cl_23.
    "! The MIME code of an attached document (BT-125-1) is one the standard admits
    METHODS br_cl_24.
    "! The scheme of an electronic address (BT-34-1, BT-49-1) is one of the EAS list
    METHODS br_cl_25.
    "! The scheme of a deliver-to location identifier (BT-71-1) is one of ISO 6523 ICD
    METHODS br_cl_26.

    "! A code that is not in its list: a finding - nothing for an empty code
    METHODS code
      IMPORTING
        list TYPE string
        code TYPE string
        rule TYPE string
        term TYPE string
        path TYPE string.

    " ---- the VAT rules per category ----
    "! An invoice with a standard rated (S) line, allowance or charge has a VAT breakdown row of S
    METHODS br_s_01.
    "! For a line of S (standard rated) the seller has a VAT identifier (BT-31), a tax
    "! registration identifier (BT-32) or a tax representative with a VAT identifier (BT-63)
    METHODS br_s_02.
    "! For an allowance on document level of S (standard rated) the seller has a VAT identifier
    "! (BT-31), a tax registration identifier (BT-32) or a tax representative with a VAT
    "! identifier (BT-63)
    METHODS br_s_03.
    "! For a charge on document level of S (standard rated) the seller has a VAT identifier
    "! (BT-31), a tax registration identifier (BT-32) or a tax representative with a VAT
    "! identifier (BT-63)
    METHODS br_s_04.
    "! The VAT rate of a line of S (BT-152) is greater than zero
    METHODS br_s_05.
    "! The VAT rate of an allowance on document level of S (BT-96) is greater than zero
    METHODS br_s_06.
    "! The VAT rate of a charge on document level of S (BT-103) is greater than zero
    METHODS br_s_07.
    "! The taxable amount of a breakdown row of S (BT-116) is the sum of its lines and charges
    "! less its allowances, per rate
    METHODS br_s_08.
    "! The tax amount of a breakdown row of S (BT-117) is its taxable amount times its rate, rounded
    METHODS br_s_09.
    "! A breakdown row of S has no exemption reason (BT-120) and no code (BT-121)
    METHODS br_s_10.
    "! An invoice with a zero rated (Z) line, allowance or charge has a VAT breakdown row of Z
    METHODS br_z_01.
    "! For a line of Z (zero rated) the seller has a VAT identifier (BT-31), a tax registration
    "! identifier (BT-32) or a tax representative with a VAT identifier (BT-63)
    METHODS br_z_02.
    "! For an allowance on document level of Z (zero rated) the seller has a VAT identifier
    "! (BT-31), a tax registration identifier (BT-32) or a tax representative with a VAT
    "! identifier (BT-63)
    METHODS br_z_03.
    "! For a charge on document level of Z (zero rated) the seller has a VAT identifier
    "! (BT-31), a tax registration identifier (BT-32) or a tax representative with a VAT
    "! identifier (BT-63)
    METHODS br_z_04.
    "! The VAT rate of a line of Z (BT-152) is zero
    METHODS br_z_05.
    "! The VAT rate of an allowance on document level of Z (BT-96) is zero
    METHODS br_z_06.
    "! The VAT rate of a charge on document level of Z (BT-103) is zero
    METHODS br_z_07.
    "! The taxable amount of a breakdown row of Z (BT-116) is the sum of its lines and charges
    "! less its allowances, per rate
    METHODS br_z_08.
    "! The tax amount of a breakdown row of Z (BT-117) is zero
    METHODS br_z_09.
    "! A breakdown row of Z has no exemption reason (BT-120) and no code (BT-121)
    METHODS br_z_10.
    "! An invoice with a exempt from VAT (E) line, allowance or charge has a VAT breakdown row of E
    METHODS br_e_01.
    "! For a line of E (exempt from VAT) the seller has a VAT identifier (BT-31), a tax
    "! registration identifier (BT-32) or a tax representative with a VAT identifier (BT-63)
    METHODS br_e_02.
    "! For an allowance on document level of E (exempt from VAT) the seller has a VAT
    "! identifier (BT-31), a tax registration identifier (BT-32) or a tax representative with a
    "! VAT identifier (BT-63)
    METHODS br_e_03.
    "! For a charge on document level of E (exempt from VAT) the seller has a VAT identifier
    "! (BT-31), a tax registration identifier (BT-32) or a tax representative with a VAT
    "! identifier (BT-63)
    METHODS br_e_04.
    "! The VAT rate of a line of E (BT-152) is zero
    METHODS br_e_05.
    "! The VAT rate of an allowance on document level of E (BT-96) is zero
    METHODS br_e_06.
    "! The VAT rate of a charge on document level of E (BT-103) is zero
    METHODS br_e_07.
    "! The taxable amount of a breakdown row of E (BT-116) is the sum of its lines and charges
    "! less its allowances, per rate
    METHODS br_e_08.
    "! The tax amount of a breakdown row of E (BT-117) is zero
    METHODS br_e_09.
    "! A breakdown row of E has an exemption reason (BT-120) or its code (BT-121)
    METHODS br_e_10.
    "! An invoice with a VAT reverse charge (AE) line, allowance or charge has a VAT breakdown
    "! row of AE
    METHODS br_ae_01.
    "! For a line of AE (VAT reverse charge) the seller has a VAT identifier (BT-31) or a tax
    "! representative with one (BT-63), and the buyer a VAT identifier (BT-48) or a legal
    "! registration identifier (BT-47)
    METHODS br_ae_02.
    "! For an allowance on document level of AE (VAT reverse charge) the seller has a VAT
    "! identifier (BT-31) or a tax representative with one (BT-63), and the buyer a VAT
    "! identifier (BT-48) or a legal registration identifier (BT-47)
    METHODS br_ae_03.
    "! For a charge on document level of AE (VAT reverse charge) the seller has a VAT
    "! identifier (BT-31) or a tax representative with one (BT-63), and the buyer a VAT
    "! identifier (BT-48) or a legal registration identifier (BT-47)
    METHODS br_ae_04.
    "! The VAT rate of a line of AE (BT-152) is zero
    METHODS br_ae_05.
    "! The VAT rate of an allowance on document level of AE (BT-96) is zero
    METHODS br_ae_06.
    "! The VAT rate of a charge on document level of AE (BT-103) is zero
    METHODS br_ae_07.
    "! The taxable amount of a breakdown row of AE (BT-116) is the sum of its lines and charges
    "! less its allowances, per rate
    METHODS br_ae_08.
    "! The tax amount of a breakdown row of AE (BT-117) is zero
    METHODS br_ae_09.
    "! A breakdown row of AE has an exemption reason (BT-120) or its code (BT-121)
    METHODS br_ae_10.
    "! An invoice with a intra-community supply (K) line, allowance or charge has a VAT
    "! breakdown row of K
    METHODS br_ic_01.
    "! For a line of K (intra-community supply) the seller has a VAT identifier (BT-31) or a
    "! tax representative with one (BT-63), and the buyer a VAT identifier (BT-48)
    METHODS br_ic_02.
    "! For an allowance on document level of K (intra-community supply) the seller has a VAT
    "! identifier (BT-31) or a tax representative with one (BT-63), and the buyer a VAT
    "! identifier (BT-48)
    METHODS br_ic_03.
    "! For a charge on document level of K (intra-community supply) the seller has a VAT
    "! identifier (BT-31) or a tax representative with one (BT-63), and the buyer a VAT
    "! identifier (BT-48)
    METHODS br_ic_04.
    "! The VAT rate of a line of K (BT-152) is zero
    METHODS br_ic_05.
    "! The VAT rate of an allowance on document level of K (BT-96) is zero
    METHODS br_ic_06.
    "! The VAT rate of a charge on document level of K (BT-103) is zero
    METHODS br_ic_07.
    "! The taxable amount of a breakdown row of K (BT-116) is the sum of its lines and charges
    "! less its allowances, per rate
    METHODS br_ic_08.
    "! The tax amount of a breakdown row of K (BT-117) is zero
    METHODS br_ic_09.
    "! A breakdown row of K has an exemption reason (BT-120) or its code (BT-121)
    METHODS br_ic_10.
    "! An invoice with a export outside the EU (G) line, allowance or charge has a VAT
    "! breakdown row of G
    METHODS br_g_01.
    "! For a line of G (export outside the EU) the seller has a VAT identifier (BT-31) or a tax
    "! representative with a VAT identifier (BT-63)
    METHODS br_g_02.
    "! For an allowance on document level of G (export outside the EU) the seller has a VAT
    "! identifier (BT-31) or a tax representative with a VAT identifier (BT-63)
    METHODS br_g_03.
    "! For a charge on document level of G (export outside the EU) the seller has a VAT
    "! identifier (BT-31) or a tax representative with a VAT identifier (BT-63)
    METHODS br_g_04.
    "! The VAT rate of a line of G (BT-152) is zero
    METHODS br_g_05.
    "! The VAT rate of an allowance on document level of G (BT-96) is zero
    METHODS br_g_06.
    "! The VAT rate of a charge on document level of G (BT-103) is zero
    METHODS br_g_07.
    "! The taxable amount of a breakdown row of G (BT-116) is the sum of its lines and charges
    "! less its allowances, per rate
    METHODS br_g_08.
    "! The tax amount of a breakdown row of G (BT-117) is zero
    METHODS br_g_09.
    "! A breakdown row of G has an exemption reason (BT-120) or its code (BT-121)
    METHODS br_g_10.
    "! An invoice with a not subject to VAT (O) line, allowance or charge has a VAT breakdown
    "! row of O
    METHODS br_o_01.
    "! For a line of O (not subject to VAT) neither the seller (BT-31), nor a tax
    "! representative (BT-63), nor the buyer (BT-48) has a VAT identifier
    METHODS br_o_02.
    "! For an allowance on document level of O (not subject to VAT) neither the seller (BT-31),
    "! nor a tax representative (BT-63), nor the buyer (BT-48) has a VAT identifier
    METHODS br_o_03.
    "! For a charge on document level of O (not subject to VAT) neither the seller (BT-31), nor
    "! a tax representative (BT-63), nor the buyer (BT-48) has a VAT identifier
    METHODS br_o_04.
    "! The VAT rate of a line of O (BT-152) is not given (zero in the model)
    METHODS br_o_05.
    "! The VAT rate of an allowance on document level of O (BT-96) is not given (zero in the model)
    METHODS br_o_06.
    "! The VAT rate of a charge on document level of O (BT-103) is not given (zero in the model)
    METHODS br_o_07.
    "! The taxable amount of a breakdown row of O (BT-116) is the sum of its lines and charges
    "! less its allowances, per rate
    METHODS br_o_08.
    "! The tax amount of a breakdown row of O (BT-117) is zero
    METHODS br_o_09.
    "! A breakdown row of O has an exemption reason (BT-120) or its code (BT-121)
    METHODS br_o_10.
    "! An invoice with a IGIC (Canary Islands) (L) line, allowance or charge has a VAT
    "! breakdown row of L
    METHODS br_af_01.
    "! For a line of L (IGIC (Canary Islands)) the seller has a VAT identifier (BT-31), a tax
    "! registration identifier (BT-32) or a tax representative with a VAT identifier (BT-63)
    METHODS br_af_02.
    "! For an allowance on document level of L (IGIC (Canary Islands)) the seller has a VAT
    "! identifier (BT-31), a tax registration identifier (BT-32) or a tax representative with a
    "! VAT identifier (BT-63)
    METHODS br_af_03.
    "! For a charge on document level of L (IGIC (Canary Islands)) the seller has a VAT
    "! identifier (BT-31), a tax registration identifier (BT-32) or a tax representative with a
    "! VAT identifier (BT-63)
    METHODS br_af_04.
    "! The VAT rate of a line of L (BT-152) is zero or greater
    METHODS br_af_05.
    "! The VAT rate of an allowance on document level of L (BT-96) is zero or greater
    METHODS br_af_06.
    "! The VAT rate of a charge on document level of L (BT-103) is zero or greater
    METHODS br_af_07.
    "! The taxable amount of a breakdown row of L (BT-116) is the sum of its lines and charges
    "! less its allowances, per rate
    METHODS br_af_08.
    "! The tax amount of a breakdown row of L (BT-117) is its taxable amount times its rate, rounded
    METHODS br_af_09.
    "! A breakdown row of L has no exemption reason (BT-120) and no code (BT-121)
    METHODS br_af_10.
    "! An invoice with a IPSI (Ceuta and Melilla) (M) line, allowance or charge has a VAT
    "! breakdown row of M
    METHODS br_ag_01.
    "! For a line of M (IPSI (Ceuta and Melilla)) the seller has a VAT identifier (BT-31), a
    "! tax registration identifier (BT-32) or a tax representative with a VAT identifier
    "! (BT-63)
    METHODS br_ag_02.
    "! For an allowance on document level of M (IPSI (Ceuta and Melilla)) the seller has a VAT
    "! identifier (BT-31), a tax registration identifier (BT-32) or a tax representative with a
    "! VAT identifier (BT-63)
    METHODS br_ag_03.
    "! For a charge on document level of M (IPSI (Ceuta and Melilla)) the seller has a VAT
    "! identifier (BT-31), a tax registration identifier (BT-32) or a tax representative with a
    "! VAT identifier (BT-63)
    METHODS br_ag_04.
    "! The VAT rate of a line of M (BT-152) is zero or greater
    METHODS br_ag_05.
    "! The VAT rate of an allowance on document level of M (BT-96) is zero or greater
    METHODS br_ag_06.
    "! The VAT rate of a charge on document level of M (BT-103) is zero or greater
    METHODS br_ag_07.
    "! The taxable amount of a breakdown row of M (BT-116) is the sum of its lines and charges
    "! less its allowances, per rate
    METHODS br_ag_08.
    "! The tax amount of a breakdown row of M (BT-117) is its taxable amount times its rate, rounded
    METHODS br_ag_09.
    "! A breakdown row of M has no exemption reason (BT-120) and no code (BT-121)
    METHODS br_ag_10.
    "! An invoice with an intra-community supply (K) has an actual delivery date (BT-72) or an
    "! invoicing period (BG-14)
    METHODS br_ic_11.
    "! An invoice with an intra-community supply (K) has the country of the deliver-to address
    "! (BT-80)
    METHODS br_ic_12.
    "! An invoice with a breakdown row of O (not subject to VAT) has no other breakdown row
    METHODS br_o_11.
    "! An invoice with a breakdown row of O has no line of another VAT category
    METHODS br_o_12.
    "! An invoice with a breakdown row of O has no allowance on document level of another VAT
    "! category
    METHODS br_o_13.
    "! An invoice with a breakdown row of O has no charge on document level of another VAT category
    METHODS br_o_14.
    "! An invoice with split payment (B) is a domestic Italian invoice: seller and buyer in Italy
    METHODS br_b_01.
    "! An invoice with split payment (B) has no line, allowance or charge of the category S
    METHODS br_b_02.

    "! True when a line, an allowance or a charge has the VAT category
    METHODS uses
      IMPORTING
        category      TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! BR-x-01: a VAT breakdown row of the category when it is used
    "! @parameter single | the category has one rate only, so exactly one row - a category
    "!                     with several rates (S, L, M) has one row per rate
    METHODS cat_breakdown
      IMPORTING
        category TYPE string
        rule     TYPE string
        single   TYPE abap_bool DEFAULT abap_false.

    "! BR-x-02 to -04: the VAT identifiers a line (LINE), an allowance (ALLOWANCE) or a
    "! charge (CHARGE) of the category asks for: VAT_TAX_REP, VAT_REP, VAT_REP_BUYER,
    "! VAT_REP_BUYER_LEGAL, or NONE for none at all
    METHODS cat_identifiers
      IMPORTING
        category TYPE string
        rule     TYPE string
        what     TYPE string
        ids      TYPE string.

    "! BR-x-05 to -07: the rate of the lines, allowances or charges of the category -
    "! POSITIVE, ZERO, NONE (zero in the model) or NOT_NEGATIVE
    METHODS cat_rate
      IMPORTING
        category TYPE string
        rule     TYPE string
        what     TYPE string
        term     TYPE string
        mode     TYPE string.

    "! BR-x-08: the taxable amount of every breakdown row of the category
    METHODS cat_taxable
      IMPORTING
        category TYPE string
        rule     TYPE string.

    "! BR-x-09: the tax amount of every breakdown row of the category - zero, or the
    "! taxable amount times the rate
    METHODS cat_tax
      IMPORTING
        category TYPE string
        rule     TYPE string
        zero     TYPE abap_bool.

    "! BR-x-10: an exemption reason, asked for or not allowed
    METHODS cat_exemption
      IMPORTING
        category TYPE string
        rule     TYPE string
        required TYPE abap_bool.

    METHODS ic_delivery_date.
    METHODS ic_delivery_country.

    "! BR-O-11 to -14: with the category O nothing of another category (VAT, LINE,
    "! ALLOWANCE, CHARGE)
    METHODS o_only
      IMPORTING
        rule TYPE string
        what TYPE string.

    METHODS b_domestic.
    METHODS b_not_standard.

    "! True when the VAT identifier starts with the code of a country (or EL, Greece)
    CLASS-METHODS has_country_prefix
      IMPORTING
        vat_id        TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! An amount does not equal what it is calculated from
    METHODS sum_differs
      IMPORTING
        rule     TYPE string
        term     TYPE string
        path     TYPE string
        expected TYPE zabapdoc_cl_adoc_einv=>ty_amount
        actual   TYPE zabapdoc_cl_adoc_einv=>ty_amount
        what     TYPE string.

ENDCLASS.


CLASS zabapdoc_cl_adoc_einv_rule IMPLEMENTATION.

  METHOD check.

    DATA lo_rule TYPE REF TO zabapdoc_cl_adoc_einv_rule.
    CREATE OBJECT lo_rule TYPE zabapdoc_cl_adoc_einv_rule.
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
    lo_rule->br_co_03( ).
    lo_rule->br_co_04( ).
    lo_rule->br_co_09( ).
    lo_rule->br_co_10( ).
    lo_rule->br_co_11( ).
    lo_rule->br_co_12( ).
    lo_rule->br_co_13( ).
    lo_rule->br_co_14( ).
    lo_rule->br_co_15( ).
    lo_rule->br_co_16( ).
    lo_rule->br_co_17( ).
    lo_rule->br_co_18( ).
    lo_rule->br_co_21( ).
    lo_rule->br_co_22( ).
    lo_rule->br_co_23( ).
    lo_rule->br_co_24( ).
    lo_rule->br_co_25( ).
    lo_rule->br_co_26( ).
    lo_rule->br_cl_01( ).
    lo_rule->br_cl_04( ).
    lo_rule->br_cl_05( ).
    lo_rule->br_cl_06( ).
    lo_rule->br_cl_07( ).
    lo_rule->br_cl_08( ).
    lo_rule->br_cl_10( ).
    lo_rule->br_cl_11( ).
    lo_rule->br_cl_13( ).
    lo_rule->br_cl_14( ).
    lo_rule->br_cl_15( ).
    lo_rule->br_cl_16( ).
    lo_rule->br_cl_17( ).
    lo_rule->br_cl_18( ).
    lo_rule->br_cl_19( ).
    lo_rule->br_cl_20( ).
    lo_rule->br_cl_21( ).
    lo_rule->br_cl_22( ).
    lo_rule->br_cl_23( ).
    lo_rule->br_cl_24( ).
    lo_rule->br_cl_25( ).
    lo_rule->br_cl_26( ).
    lo_rule->br_s_01( ).
    lo_rule->br_s_02( ).
    lo_rule->br_s_03( ).
    lo_rule->br_s_04( ).
    lo_rule->br_s_05( ).
    lo_rule->br_s_06( ).
    lo_rule->br_s_07( ).
    lo_rule->br_s_08( ).
    lo_rule->br_s_09( ).
    lo_rule->br_s_10( ).
    lo_rule->br_z_01( ).
    lo_rule->br_z_02( ).
    lo_rule->br_z_03( ).
    lo_rule->br_z_04( ).
    lo_rule->br_z_05( ).
    lo_rule->br_z_06( ).
    lo_rule->br_z_07( ).
    lo_rule->br_z_08( ).
    lo_rule->br_z_09( ).
    lo_rule->br_z_10( ).
    lo_rule->br_e_01( ).
    lo_rule->br_e_02( ).
    lo_rule->br_e_03( ).
    lo_rule->br_e_04( ).
    lo_rule->br_e_05( ).
    lo_rule->br_e_06( ).
    lo_rule->br_e_07( ).
    lo_rule->br_e_08( ).
    lo_rule->br_e_09( ).
    lo_rule->br_e_10( ).
    lo_rule->br_ae_01( ).
    lo_rule->br_ae_02( ).
    lo_rule->br_ae_03( ).
    lo_rule->br_ae_04( ).
    lo_rule->br_ae_05( ).
    lo_rule->br_ae_06( ).
    lo_rule->br_ae_07( ).
    lo_rule->br_ae_08( ).
    lo_rule->br_ae_09( ).
    lo_rule->br_ae_10( ).
    lo_rule->br_ic_01( ).
    lo_rule->br_ic_02( ).
    lo_rule->br_ic_03( ).
    lo_rule->br_ic_04( ).
    lo_rule->br_ic_05( ).
    lo_rule->br_ic_06( ).
    lo_rule->br_ic_07( ).
    lo_rule->br_ic_08( ).
    lo_rule->br_ic_09( ).
    lo_rule->br_ic_10( ).
    lo_rule->br_g_01( ).
    lo_rule->br_g_02( ).
    lo_rule->br_g_03( ).
    lo_rule->br_g_04( ).
    lo_rule->br_g_05( ).
    lo_rule->br_g_06( ).
    lo_rule->br_g_07( ).
    lo_rule->br_g_08( ).
    lo_rule->br_g_09( ).
    lo_rule->br_g_10( ).
    lo_rule->br_o_01( ).
    lo_rule->br_o_02( ).
    lo_rule->br_o_03( ).
    lo_rule->br_o_04( ).
    lo_rule->br_o_05( ).
    lo_rule->br_o_06( ).
    lo_rule->br_o_07( ).
    lo_rule->br_o_08( ).
    lo_rule->br_o_09( ).
    lo_rule->br_o_10( ).
    lo_rule->br_af_01( ).
    lo_rule->br_af_02( ).
    lo_rule->br_af_03( ).
    lo_rule->br_af_04( ).
    lo_rule->br_af_05( ).
    lo_rule->br_af_06( ).
    lo_rule->br_af_07( ).
    lo_rule->br_af_08( ).
    lo_rule->br_af_09( ).
    lo_rule->br_af_10( ).
    lo_rule->br_ag_01( ).
    lo_rule->br_ag_02( ).
    lo_rule->br_ag_03( ).
    lo_rule->br_ag_04( ).
    lo_rule->br_ag_05( ).
    lo_rule->br_ag_06( ).
    lo_rule->br_ag_07( ).
    lo_rule->br_ag_08( ).
    lo_rule->br_ag_09( ).
    lo_rule->br_ag_10( ).
    lo_rule->br_ic_11( ).
    lo_rule->br_ic_12( ).
    lo_rule->br_o_11( ).
    lo_rule->br_o_12( ).
    lo_rule->br_o_13( ).
    lo_rule->br_o_14( ).
    lo_rule->br_b_01( ).
    lo_rule->br_b_02( ).

    result = lo_rule->mt_finding.

  ENDMETHOD.

  METHOD add.

    DATA temp229 TYPE zabapdoc_cl_adoc_einv=>ty_s_finding.
    DATA temp76 TYPE zabapdoc_cl_adoc_einv=>ty_s_finding-severity.
    CLEAR temp229.
    temp229-rule = rule.
    IF warning = abap_true.
      temp76 = zabapdoc_cl_adoc_einv=>severity-warning.
    ELSE.
      temp76 = zabapdoc_cl_adoc_einv=>severity-error.
    ENDIF.
    temp229-severity = temp76.
    temp229-term = term.
    temp229-path = path.
    temp229-text = text.
    INSERT temp229 INTO TABLE mt_finding.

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

    LOOP AT ms_invoice-t_line TRANSPORTING NO FIELDS WHERE id IS INITIAL.
      add( rule = `BR-21` term = `BT-126` path = |{ line_path( sy-tabix ) }-ID| text = `A line has no identifier.` ).
    ENDLOOP.

  ENDMETHOD.

  METHOD br_23.

    DATA ls_line LIKE LINE OF ms_invoice-t_line.
    LOOP AT ms_invoice-t_line INTO ls_line WHERE unit IS INITIAL.
      add( rule = `BR-23` term = `BT-130` path = |{ line_path( sy-tabix ) }-UNIT|
           text = |Line { ls_line-id } has no unit of measure.| ).
    ENDLOOP.

  ENDMETHOD.

  METHOD br_25.

    DATA ls_line LIKE LINE OF ms_invoice-t_line.
    LOOP AT ms_invoice-t_line INTO ls_line WHERE name IS INITIAL.
      add( rule = `BR-25` term = `BT-153` path = |{ line_path( sy-tabix ) }-NAME|
           text = |Line { ls_line-id } does not name its item.| ).
    ENDLOOP.

  ENDMETHOD.

  METHOD br_27.

    DATA ls_line LIKE LINE OF ms_invoice-t_line.
    LOOP AT ms_invoice-t_line INTO ls_line WHERE net_price < 0.
      add( rule = `BR-27` term = `BT-146` path = |{ line_path( sy-tabix ) }-NET_PRICE|
           text = |The net price of line { ls_line-id } is negative.| ).
    ENDLOOP.

  ENDMETHOD.

  METHOD br_28.

    DATA ls_line LIKE LINE OF ms_invoice-t_line.
    LOOP AT ms_invoice-t_line INTO ls_line WHERE gross_price < 0.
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

    DATA ls_line LIKE LINE OF ms_invoice-t_line.
    LOOP AT ms_invoice-t_line INTO ls_line
         WHERE period_start IS NOT INITIAL AND period_end IS NOT INITIAL.
      IF ls_line-period_end < ls_line-period_start.
        add( rule = `BR-30` term = `BT-135` path = |{ line_path( sy-tabix ) }-PERIOD_END|
             text = |The period of line { ls_line-id } ends before it starts.| ).
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD br_32.

    LOOP AT ms_invoice-t_allowance_charge TRANSPORTING NO FIELDS WHERE charge = abap_false AND vat_category IS INITIAL.
      add( rule = `BR-32` term = `BT-95` path = |T_ALLOWANCE_CHARGE[{ sy-tabix }]-VAT_CATEGORY|
           text = `An allowance on the document has no VAT category.` ).
    ENDLOOP.

  ENDMETHOD.

  METHOD br_33.

    LOOP AT ms_invoice-t_allowance_charge TRANSPORTING NO FIELDS
         WHERE charge = abap_false AND reason IS INITIAL AND reason_code IS INITIAL.
      add( rule = `BR-33` term = `BT-97` path = |T_ALLOWANCE_CHARGE[{ sy-tabix }]-REASON|
           text = `An allowance on the document gives no reason.` ).
    ENDLOOP.

  ENDMETHOD.

  METHOD br_37.

    LOOP AT ms_invoice-t_allowance_charge TRANSPORTING NO FIELDS WHERE charge = abap_true AND vat_category IS INITIAL.
      add( rule = `BR-37` term = `BT-102` path = |T_ALLOWANCE_CHARGE[{ sy-tabix }]-VAT_CATEGORY|
           text = `A charge on the document has no VAT category.` ).
    ENDLOOP.

  ENDMETHOD.

  METHOD br_38.

    LOOP AT ms_invoice-t_allowance_charge TRANSPORTING NO FIELDS
         WHERE charge = abap_true AND reason IS INITIAL AND reason_code IS INITIAL.
      add( rule = `BR-38` term = `BT-104` path = |T_ALLOWANCE_CHARGE[{ sy-tabix }]-REASON|
           text = `A charge on the document gives no reason.` ).
    ENDLOOP.

  ENDMETHOD.

  METHOD br_42.

    DATA ls_line LIKE LINE OF ms_invoice-t_line.
      DATA lv_line LIKE sy-tabix.
    LOOP AT ms_invoice-t_line INTO ls_line.
      lv_line = sy-tabix.
      LOOP AT ls_line-t_allowance_charge TRANSPORTING NO FIELDS
           WHERE charge = abap_false AND reason IS INITIAL AND reason_code IS INITIAL.
        add( rule = `BR-42` term = `BT-139` path = |{ line_path( lv_line ) }-T_ALLOWANCE_CHARGE[{ sy-tabix }]-REASON|
             text = |An allowance of line { ls_line-id } gives no reason.| ).
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

  METHOD br_44.

    DATA ls_line LIKE LINE OF ms_invoice-t_line.
      DATA lv_line LIKE sy-tabix.
    LOOP AT ms_invoice-t_line INTO ls_line.
      lv_line = sy-tabix.
      LOOP AT ls_line-t_allowance_charge TRANSPORTING NO FIELDS
           WHERE charge = abap_true AND reason IS INITIAL AND reason_code IS INITIAL.
        add( rule = `BR-44` term = `BT-144` path = |{ line_path( lv_line ) }-T_ALLOWANCE_CHARGE[{ sy-tabix }]-REASON|
             text = |A charge of line { ls_line-id } gives no reason.| ).
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

  METHOD br_47.

    LOOP AT ms_invoice-t_vat TRANSPORTING NO FIELDS WHERE category IS INITIAL.
      add( rule = `BR-47` term = `BT-118` path = |T_VAT[{ sy-tabix }]-CATEGORY|
           text = `A row of the VAT breakdown has no VAT category.` ).
    ENDLOOP.

  ENDMETHOD.

  METHOD br_49.

    " BT-20, BT-83 and BT-90 stand outside the payment means in CII
    DATA ls_payment LIKE ms_invoice-payment.
    ls_payment = ms_invoice-payment.
    CLEAR: ls_payment-terms, ls_payment-remittance, ls_payment-mandate-creditor_id.
    IF ls_payment IS NOT INITIAL AND ls_payment-means_code IS INITIAL.
      add( rule = `BR-49` term = `BT-81` path = `PAYMENT-MEANS_CODE`
           text = `The payment instructions have no payment means code.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_50.

    LOOP AT ms_invoice-payment-t_account TRANSPORTING NO FIELDS WHERE id IS INITIAL.
      add( rule = `BR-50` term = `BT-84` path = |PAYMENT-T_ACCOUNT[{ sy-tabix }]-ID|
           text = `A credit transfer has no account identifier.` ).
    ENDLOOP.

  ENDMETHOD.

  METHOD br_51.

    IF ms_invoice-payment-card IS NOT INITIAL AND ms_invoice-payment-card-number IS INITIAL.
      add( rule = `BR-51` term = `BT-87` path = `PAYMENT-CARD-NUMBER`
           text = `The payment card has no account number.` ).
    ENDIF.
    " the first 6 and the last 4 digits at the most, never the whole number
    IF strlen( ms_invoice-payment-card-number ) > 10.
      add( rule = `BR-51` term = `BT-87` path = `PAYMENT-CARD-NUMBER` warning = abap_true
           text = `The account number of the payment card has more than 10 characters, it must not be given in full.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_52.

    LOOP AT ms_invoice-t_attachment TRANSPORTING NO FIELDS WHERE id IS INITIAL.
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

    DATA ls_line LIKE LINE OF ms_invoice-t_line.
      DATA lv_line LIKE sy-tabix.
    LOOP AT ms_invoice-t_line INTO ls_line.
      lv_line = sy-tabix.
      LOOP AT ls_line-t_attribute TRANSPORTING NO FIELDS WHERE name IS INITIAL OR value IS INITIAL.
        add( rule = `BR-54` term = `BG-32` path = |{ line_path( lv_line ) }-T_ATTRIBUTE[{ sy-tabix }]|
             text = |An attribute of the item of line { ls_line-id } lacks its name or its value.| ).
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

  METHOD br_55.

    LOOP AT ms_invoice-t_preceding TRANSPORTING NO FIELDS WHERE number IS INITIAL.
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

    DATA ls_line LIKE LINE OF ms_invoice-t_line.
    LOOP AT ms_invoice-t_line INTO ls_line WHERE standard_id-id IS NOT INITIAL AND standard_id-scheme IS INITIAL.
      add( rule = `BR-64` term = `BT-157-1` path = |{ line_path( sy-tabix ) }-STANDARD_ID-SCHEME|
           text = |The standard identifier of the item of line { ls_line-id } has no scheme.| ).
    ENDLOOP.

  ENDMETHOD.

  METHOD br_65.

    DATA ls_line LIKE LINE OF ms_invoice-t_line.
      DATA lv_line LIKE sy-tabix.
    LOOP AT ms_invoice-t_line INTO ls_line.
      lv_line = sy-tabix.
      LOOP AT ls_line-t_classification TRANSPORTING NO FIELDS WHERE id IS NOT INITIAL AND scheme IS INITIAL.
        add( rule = `BR-65` term = `BT-158-1` path = |{ line_path( lv_line ) }-T_CLASSIFICATION[{ sy-tabix }]-SCHEME|
             text = |A classification of the item of line { ls_line-id } has no scheme.| ).
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

  METHOD sum_differs.

    IF expected <> actual.
      add( rule = rule term = term path = path
           text = |{ what } is { actual }, but { expected } by calculation.| ).
    ENDIF.

  ENDMETHOD.

  METHOD has_country_prefix.
    DATA lv_prefix TYPE string.
    DATA temp5 TYPE xsdboolean.

    IF strlen( vat_id ) < 3.
      RETURN.
    ENDIF.
    lv_prefix = substring( val = vat_id len = 2 ).
    temp5 = boolc( lv_prefix = `EL`
OR zabapdoc_cl_adoc_einv_code=>exists( list = zabapdoc_cl_adoc_einv_code=>list-country
code = lv_prefix ) = abap_true ).
    result = temp5.

  ENDMETHOD.

  METHOD br_co_03.

    IF ms_invoice-tax_point_date IS NOT INITIAL AND ms_invoice-tax_point_code IS NOT INITIAL.
      add( rule = `BR-CO-03` term = `BT-8` path = `TAX_POINT_CODE`
           text = `The VAT point date and the VAT point date code are both given; only one may be.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_co_04.

    DATA ls_line LIKE LINE OF ms_invoice-t_line.
    LOOP AT ms_invoice-t_line INTO ls_line WHERE vat_category IS INITIAL.
      add( rule = `BR-CO-04` term = `BT-151` path = |{ line_path( sy-tabix ) }-VAT_CATEGORY|
           text = |Line { ls_line-id } has no VAT category.| ).
    ENDLOOP.

  ENDMETHOD.

  METHOD br_co_09.

    DATA temp230 TYPE string_table.
    DATA lt_vat_id LIKE temp230.
    DATA temp232 TYPE string_table.
    DATA lt_path LIKE temp232.
    DATA temp234 TYPE string_table.
    DATA lt_term LIKE temp234.
    DATA lv_vat_id LIKE LINE OF lt_vat_id.
      DATA lv_index LIKE sy-tabix.
        FIELD-SYMBOLS <temp236> LIKE LINE OF lt_term.
        DATA temp237 LIKE sy-tabix.
        FIELD-SYMBOLS <temp77> LIKE LINE OF lt_path.
        DATA temp78 LIKE sy-tabix.
    CLEAR temp230.
    INSERT ms_invoice-seller-vat_id INTO TABLE temp230.
    INSERT ms_invoice-buyer-vat_id INTO TABLE temp230.
    INSERT ms_invoice-tax_representative-vat_id INTO TABLE temp230.
    lt_vat_id = temp230.
    CLEAR temp232.
    INSERT `SELLER-VAT_ID` INTO TABLE temp232.
    INSERT `BUYER-VAT_ID` INTO TABLE temp232.
    INSERT `TAX_REPRESENTATIVE-VAT_ID` INTO TABLE temp232.
    lt_path = temp232.
    CLEAR temp234.
    INSERT `BT-31` INTO TABLE temp234.
    INSERT `BT-48` INTO TABLE temp234.
    INSERT `BT-63` INTO TABLE temp234.
    lt_term = temp234.
    LOOP AT lt_vat_id INTO lv_vat_id WHERE table_line IS NOT INITIAL.
      lv_index = sy-tabix.
      IF has_country_prefix( lv_vat_id ) = abap_false.
        temp237 = sy-tabix.
        READ TABLE lt_term INDEX lv_index ASSIGNING <temp236>.
        sy-tabix = temp237.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        temp78 = sy-tabix.
        READ TABLE lt_path INDEX lv_index ASSIGNING <temp77>.
        sy-tabix = temp78.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        add( rule = `BR-CO-09` term = <temp236> path = <temp77>
             text = |The VAT identifier { lv_vat_id } does not start with the code of a country.| ).
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD br_co_10.

    DATA temp238 TYPE zabapdoc_cl_adoc_einv=>ty_amount.
    DATA temp79 TYPE zabapdoc_cl_adoc_einv=>ty_amount.
    DATA sum LIKE temp79.
    DATA line LIKE LINE OF ms_invoice-t_line.
    temp79 = 0.
    sum = temp79.
    LOOP AT ms_invoice-t_line INTO line.
      sum = sum + line-net_amount.
    ENDLOOP.
    temp238 = sum.
    sum_differs( rule = `BR-CO-10` term = `BT-106` path = `TOTALS-LINE_TOTAL`
                 expected = temp238
                 actual   = ms_invoice-totals-line_total
                 what     = `The sum of the line net amounts` ).

  ENDMETHOD.

  METHOD br_co_11.

    DATA temp239 TYPE zabapdoc_cl_adoc_einv=>ty_amount.
    DATA temp80 TYPE zabapdoc_cl_adoc_einv=>ty_amount.
    DATA sum LIKE temp80.
    DATA charge LIKE LINE OF ms_invoice-t_allowance_charge.
    temp80 = 0.
    sum = temp80.
    LOOP AT ms_invoice-t_allowance_charge INTO charge WHERE charge = abap_false.
      sum = sum + charge-amount.
    ENDLOOP.
    temp239 = sum.
    sum_differs( rule = `BR-CO-11` term = `BT-107` path = `TOTALS-ALLOWANCE_TOTAL`
                 expected = temp239
                 actual   = ms_invoice-totals-allowance_total
                 what     = `The sum of the allowances` ).

  ENDMETHOD.

  METHOD br_co_12.

    DATA temp240 TYPE zabapdoc_cl_adoc_einv=>ty_amount.
    DATA temp81 TYPE zabapdoc_cl_adoc_einv=>ty_amount.
    DATA sum LIKE temp81.
    DATA charge LIKE LINE OF ms_invoice-t_allowance_charge.
    temp81 = 0.
    sum = temp81.
    LOOP AT ms_invoice-t_allowance_charge INTO charge WHERE charge = abap_true.
      sum = sum + charge-amount.
    ENDLOOP.
    temp240 = sum.
    sum_differs( rule = `BR-CO-12` term = `BT-108` path = `TOTALS-CHARGE_TOTAL`
                 expected = temp240
                 actual   = ms_invoice-totals-charge_total
                 what     = `The sum of the charges` ).

  ENDMETHOD.

  METHOD br_co_13.

    DATA ls_totals LIKE ms_invoice-totals.
    ls_totals = ms_invoice-totals.
    sum_differs( rule = `BR-CO-13` term = `BT-109` path = `TOTALS-NET_TOTAL`
                 expected = ls_totals-line_total - ls_totals-allowance_total + ls_totals-charge_total
                 actual   = ls_totals-net_total
                 what     = `The total without VAT` ).

  ENDMETHOD.

  METHOD br_co_14.

    DATA temp241 TYPE zabapdoc_cl_adoc_einv=>ty_amount.
    DATA temp82 TYPE zabapdoc_cl_adoc_einv=>ty_amount.
    DATA sum LIKE temp82.
    DATA vat LIKE LINE OF ms_invoice-t_vat.
    temp82 = 0.
    sum = temp82.
    LOOP AT ms_invoice-t_vat INTO vat.
      sum = sum + vat-tax_amount.
    ENDLOOP.
    temp241 = sum.
    sum_differs( rule = `BR-CO-14` term = `BT-110` path = `TOTALS-VAT_TOTAL`
                 expected = temp241
                 actual   = ms_invoice-totals-vat_total
                 what     = `The VAT total` ).

  ENDMETHOD.

  METHOD br_co_15.

    DATA ls_totals LIKE ms_invoice-totals.
    ls_totals = ms_invoice-totals.
    sum_differs( rule = `BR-CO-15` term = `BT-112` path = `TOTALS-GROSS_TOTAL`
                 expected = ls_totals-net_total + ls_totals-vat_total
                 actual   = ls_totals-gross_total
                 what     = `The total with VAT` ).

  ENDMETHOD.

  METHOD br_co_16.

    DATA ls_totals LIKE ms_invoice-totals.
    ls_totals = ms_invoice-totals.
    sum_differs( rule = `BR-CO-16` term = `BT-115` path = `TOTALS-DUE`
                 expected = ls_totals-gross_total - ls_totals-paid + ls_totals-rounding
                 actual   = ls_totals-due
                 what     = `The amount due` ).

  ENDMETHOD.

  METHOD br_co_17.

    DATA ls_vat LIKE LINE OF ms_invoice-t_vat.
    LOOP AT ms_invoice-t_vat INTO ls_vat.
      tax_amount( rule = `BR-CO-17` path = |T_VAT[{ sy-tabix }]-TAX_AMOUNT| vat = ls_vat ).
    ENDLOOP.

  ENDMETHOD.

  METHOD tax_amount.

    TYPES ty_exact TYPE p LENGTH 16 DECIMALS 10.

    DATA temp242 TYPE ty_exact.
    DATA lv_exact LIKE temp242.
    DATA temp243 TYPE zabapdoc_cl_adoc_einv=>ty_amount.
    DATA lv_rounded LIKE temp243.
    temp242 = vat-taxable_amount * vat-rate / 100.
    lv_exact = temp242.
    temp243 = lv_exact.
    lv_rounded = temp243.
    IF abs( vat-tax_amount - lv_rounded ) >= 1.
      add( rule = rule term = `BT-117` path = path
           text = |The tax amount of the VAT category { vat-category } at { vat-rate } % is { vat-tax_amount }, | &&
                  |but { lv_rounded } by calculation.| ).
    ELSEIF vat-tax_amount <> lv_rounded.
      add( rule = rule term = `BT-117` path = path warning = abap_true
           text = |The tax amount of the VAT category { vat-category } at { vat-rate } % is { vat-tax_amount }, | &&
                  |but { lv_rounded } rounded; less than one unit off.| ).
    ENDIF.

  ENDMETHOD.

  METHOD br_co_18.

    IF ms_invoice-t_vat IS INITIAL.
      add( rule = `BR-CO-18` term = `BG-23` path = `T_VAT` text = `The invoice has no VAT breakdown.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_co_21.

    LOOP AT ms_invoice-t_allowance_charge TRANSPORTING NO FIELDS
         WHERE charge = abap_false AND reason IS INITIAL AND reason_code IS INITIAL.
      add( rule = `BR-CO-21` term = `BG-20` path = |T_ALLOWANCE_CHARGE[{ sy-tabix }]|
           text = `An allowance on the document has neither a reason nor a reason code.` ).
    ENDLOOP.

  ENDMETHOD.

  METHOD br_co_22.

    LOOP AT ms_invoice-t_allowance_charge TRANSPORTING NO FIELDS
         WHERE charge = abap_true AND reason IS INITIAL AND reason_code IS INITIAL.
      add( rule = `BR-CO-22` term = `BG-21` path = |T_ALLOWANCE_CHARGE[{ sy-tabix }]|
           text = `A charge on the document has neither a reason nor a reason code.` ).
    ENDLOOP.

  ENDMETHOD.

  METHOD br_co_23.

    DATA ls_line LIKE LINE OF ms_invoice-t_line.
      DATA lv_line LIKE sy-tabix.
    LOOP AT ms_invoice-t_line INTO ls_line.
      lv_line = sy-tabix.
      LOOP AT ls_line-t_allowance_charge TRANSPORTING NO FIELDS
           WHERE charge = abap_false AND reason IS INITIAL AND reason_code IS INITIAL.
        add( rule = `BR-CO-23` term = `BG-27` path = |{ line_path( lv_line ) }-T_ALLOWANCE_CHARGE[{ sy-tabix }]|
             text = |An allowance of line { ls_line-id } has neither a reason nor a reason code.| ).
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

  METHOD br_co_24.

    DATA ls_line LIKE LINE OF ms_invoice-t_line.
      DATA lv_line LIKE sy-tabix.
    LOOP AT ms_invoice-t_line INTO ls_line.
      lv_line = sy-tabix.
      LOOP AT ls_line-t_allowance_charge TRANSPORTING NO FIELDS
           WHERE charge = abap_true AND reason IS INITIAL AND reason_code IS INITIAL.
        add( rule = `BR-CO-24` term = `BG-28` path = |{ line_path( lv_line ) }-T_ALLOWANCE_CHARGE[{ sy-tabix }]|
             text = |A charge of line { ls_line-id } has neither a reason nor a reason code.| ).
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

  METHOD br_co_25.

    IF ms_invoice-totals-due > 0 AND ms_invoice-due_date IS INITIAL AND ms_invoice-payment-terms IS INITIAL.
      add( rule = `BR-CO-25` term = `BT-9` path = `DUE_DATE` warning = abap_true
           text = `An amount is due, but neither a due date nor payment terms are given.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_co_26.

    IF     ms_invoice-seller-t_id IS INITIAL
       AND ms_invoice-seller-legal_id-id IS INITIAL
       AND ms_invoice-seller-vat_id IS INITIAL.
      add( rule = `BR-CO-26` term = `BT-31` path = `SELLER-VAT_ID`
           text = `The seller has no identifier, no legal registration identifier and no VAT identifier.` ).
    ENDIF.

  ENDMETHOD.

  METHOD code.

    IF code IS NOT INITIAL AND zabapdoc_cl_adoc_einv_code=>exists( list = list code = code ) = abap_false.
      add( rule = rule term = term path = path text = |The code { code } is not one of the list it is taken from.| ).
    ENDIF.

  ENDMETHOD.

  METHOD br_cl_01.

    code( list = zabapdoc_cl_adoc_einv_code=>list-document_type code = ms_invoice-type_code rule = `BR-CL-01` term = `BT-3` path = `TYPE_CODE` ).

  ENDMETHOD.

  METHOD br_cl_04.

    code( list = zabapdoc_cl_adoc_einv_code=>list-currency code = ms_invoice-currency rule = `BR-CL-04` term = `BT-5` path = `CURRENCY` ).

  ENDMETHOD.

  METHOD br_cl_05.

    code( list = zabapdoc_cl_adoc_einv_code=>list-currency code = ms_invoice-tax_currency rule = `BR-CL-05` term = `BT-6` path = `TAX_CURRENCY` ).

  ENDMETHOD.

  METHOD br_cl_06.

    code( list = zabapdoc_cl_adoc_einv_code=>list-tax_point_code code = ms_invoice-tax_point_code
          rule = `BR-CL-06` term = `BT-8` path = `TAX_POINT_CODE` ).

  ENDMETHOD.

  METHOD br_cl_07.
    DATA ls_line LIKE LINE OF ms_invoice-t_line.

    code( list = zabapdoc_cl_adoc_einv_code=>list-object_scheme code = ms_invoice-object_id-scheme
          rule = `BR-CL-07` term = `BT-18-1` path = `OBJECT_ID-SCHEME` ).
    LOOP AT ms_invoice-t_line INTO ls_line.
      code( list = zabapdoc_cl_adoc_einv_code=>list-object_scheme code = ls_line-object_id-scheme
            rule = `BR-CL-07` term = `BT-128-1` path = |{ line_path( sy-tabix ) }-OBJECT_ID-SCHEME| ).
    ENDLOOP.

  ENDMETHOD.

  METHOD br_cl_08.

    DATA ls_note LIKE LINE OF ms_invoice-t_note.
    LOOP AT ms_invoice-t_note INTO ls_note.
      code( list = zabapdoc_cl_adoc_einv_code=>list-note_subject code = ls_note-subject_code
            rule = `BR-CL-08` term = `BT-21` path = |T_NOTE[{ sy-tabix }]-SUBJECT_CODE| ).
    ENDLOOP.

  ENDMETHOD.

  METHOD br_cl_10.

    DATA temp244 TYPE string_table.
    DATA lt_party LIKE temp244.
    DATA temp246 TYPE string_table.
    DATA lt_term LIKE temp246.
    DATA lv_party LIKE LINE OF lt_party.
      DATA lv_index LIKE sy-tabix.
      DATA temp248 TYPE zabapdoc_cl_adoc_einv=>ty_t_id.
      DATA lt_id LIKE temp248.
      DATA ls_id LIKE LINE OF lt_id.
        FIELD-SYMBOLS <temp249> LIKE LINE OF lt_term.
        DATA temp250 LIKE sy-tabix.
    CLEAR temp244.
    INSERT `SELLER` INTO TABLE temp244.
    INSERT `BUYER` INTO TABLE temp244.
    INSERT `PAYEE` INTO TABLE temp244.
    lt_party = temp244.
    CLEAR temp246.
    INSERT `BT-29-1` INTO TABLE temp246.
    INSERT `BT-46-1` INTO TABLE temp246.
    INSERT `BT-60-1` INTO TABLE temp246.
    lt_term = temp246.
    LOOP AT lt_party INTO lv_party.
      lv_index = sy-tabix.
      CASE lv_index.
        WHEN 1.
          temp248 = ms_invoice-seller-t_id.
        WHEN 2.
          temp248 = ms_invoice-buyer-t_id.
        WHEN OTHERS.
          temp248 = ms_invoice-payee-t_id.
      ENDCASE.
      lt_id = temp248.
      LOOP AT lt_id INTO ls_id.
        temp250 = sy-tabix.
        READ TABLE lt_term INDEX lv_index ASSIGNING <temp249>.
        sy-tabix = temp250.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        code( list = zabapdoc_cl_adoc_einv_code=>list-identifier_scheme code = ls_id-scheme
              rule = `BR-CL-10` term = <temp249> path = |{ lv_party }-T_ID[{ sy-tabix }]-SCHEME| ).
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

  METHOD br_cl_11.

    code( list = zabapdoc_cl_adoc_einv_code=>list-identifier_scheme code = ms_invoice-seller-legal_id-scheme
          rule = `BR-CL-11` term = `BT-30-1` path = `SELLER-LEGAL_ID-SCHEME` ).
    code( list = zabapdoc_cl_adoc_einv_code=>list-identifier_scheme code = ms_invoice-buyer-legal_id-scheme
          rule = `BR-CL-11` term = `BT-47-1` path = `BUYER-LEGAL_ID-SCHEME` ).
    code( list = zabapdoc_cl_adoc_einv_code=>list-identifier_scheme code = ms_invoice-payee-legal_id-scheme
          rule = `BR-CL-11` term = `BT-61-1` path = `PAYEE-LEGAL_ID-SCHEME` ).

  ENDMETHOD.

  METHOD br_cl_13.

    DATA ls_line LIKE LINE OF ms_invoice-t_line.
      DATA lv_line LIKE sy-tabix.
      DATA ls_class LIKE LINE OF ls_line-t_classification.
    LOOP AT ms_invoice-t_line INTO ls_line.
      lv_line = sy-tabix.
      LOOP AT ls_line-t_classification INTO ls_class.
        code( list = zabapdoc_cl_adoc_einv_code=>list-classification code = ls_class-scheme rule = `BR-CL-13` term = `BT-158-1`
              path = |{ line_path( lv_line ) }-T_CLASSIFICATION[{ sy-tabix }]-SCHEME| ).
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

  METHOD br_cl_14.

    code( list = zabapdoc_cl_adoc_einv_code=>list-country code = ms_invoice-seller-address-country
          rule = `BR-CL-14` term = `BT-40` path = `SELLER-ADDRESS-COUNTRY` ).
    code( list = zabapdoc_cl_adoc_einv_code=>list-country code = ms_invoice-buyer-address-country
          rule = `BR-CL-14` term = `BT-55` path = `BUYER-ADDRESS-COUNTRY` ).
    code( list = zabapdoc_cl_adoc_einv_code=>list-country code = ms_invoice-tax_representative-address-country
          rule = `BR-CL-14` term = `BT-69` path = `TAX_REPRESENTATIVE-ADDRESS-COUNTRY` ).
    code( list = zabapdoc_cl_adoc_einv_code=>list-country code = ms_invoice-delivery-address-country
          rule = `BR-CL-14` term = `BT-80` path = `DELIVERY-ADDRESS-COUNTRY` ).

  ENDMETHOD.

  METHOD br_cl_15.

    DATA ls_line LIKE LINE OF ms_invoice-t_line.
    LOOP AT ms_invoice-t_line INTO ls_line.
      code( list = zabapdoc_cl_adoc_einv_code=>list-country code = ls_line-origin_country
            rule = `BR-CL-15` term = `BT-159` path = |{ line_path( sy-tabix ) }-ORIGIN_COUNTRY| ).
    ENDLOOP.

  ENDMETHOD.

  METHOD br_cl_16.

    code( list = zabapdoc_cl_adoc_einv_code=>list-payment_means code = ms_invoice-payment-means_code
          rule = `BR-CL-16` term = `BT-81` path = `PAYMENT-MEANS_CODE` ).

  ENDMETHOD.

  METHOD br_cl_17.

    DATA ls_charge LIKE LINE OF ms_invoice-t_allowance_charge.
      DATA temp251 TYPE string.
    LOOP AT ms_invoice-t_allowance_charge INTO ls_charge.
      IF ls_charge-charge = abap_true.
        temp251 = `BT-102`.
      ELSE.
        temp251 = `BT-95`.
      ENDIF.
      code( list = zabapdoc_cl_adoc_einv_code=>list-vat_category code = ls_charge-vat_category rule = `BR-CL-17`
            term = temp251
            path = |T_ALLOWANCE_CHARGE[{ sy-tabix }]-VAT_CATEGORY| ).
    ENDLOOP.

  ENDMETHOD.

  METHOD br_cl_18.

    DATA ls_line LIKE LINE OF ms_invoice-t_line.
    DATA ls_vat LIKE LINE OF ms_invoice-t_vat.
    LOOP AT ms_invoice-t_line INTO ls_line.
      code( list = zabapdoc_cl_adoc_einv_code=>list-vat_category code = ls_line-vat_category
            rule = `BR-CL-18` term = `BT-151` path = |{ line_path( sy-tabix ) }-VAT_CATEGORY| ).
    ENDLOOP.
    LOOP AT ms_invoice-t_vat INTO ls_vat.
      code( list = zabapdoc_cl_adoc_einv_code=>list-vat_category code = ls_vat-category
            rule = `BR-CL-18` term = `BT-118` path = |T_VAT[{ sy-tabix }]-CATEGORY| ).
    ENDLOOP.

  ENDMETHOD.

  METHOD br_cl_19.

    DATA ls_charge LIKE LINE OF ms_invoice-t_allowance_charge.
    DATA ls_line LIKE LINE OF ms_invoice-t_line.
      DATA lv_line LIKE sy-tabix.
      DATA ls_line_charge LIKE LINE OF ls_line-t_allowance_charge.
    LOOP AT ms_invoice-t_allowance_charge INTO ls_charge WHERE charge = abap_false.
      code( list = zabapdoc_cl_adoc_einv_code=>list-allowance_reason code = ls_charge-reason_code
            rule = `BR-CL-19` term = `BT-98` path = |T_ALLOWANCE_CHARGE[{ sy-tabix }]-REASON_CODE| ).
    ENDLOOP.
    LOOP AT ms_invoice-t_line INTO ls_line.
      lv_line = sy-tabix.
      LOOP AT ls_line-t_allowance_charge INTO ls_line_charge WHERE charge = abap_false.
        code( list = zabapdoc_cl_adoc_einv_code=>list-allowance_reason code = ls_line_charge-reason_code rule = `BR-CL-19` term = `BT-140`
              path = |{ line_path( lv_line ) }-T_ALLOWANCE_CHARGE[{ sy-tabix }]-REASON_CODE| ).
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

  METHOD br_cl_20.

    DATA ls_charge LIKE LINE OF ms_invoice-t_allowance_charge.
    DATA ls_line LIKE LINE OF ms_invoice-t_line.
      DATA lv_line LIKE sy-tabix.
      DATA ls_line_charge LIKE LINE OF ls_line-t_allowance_charge.
    LOOP AT ms_invoice-t_allowance_charge INTO ls_charge WHERE charge = abap_true.
      code( list = zabapdoc_cl_adoc_einv_code=>list-charge_reason code = ls_charge-reason_code
            rule = `BR-CL-20` term = `BT-105` path = |T_ALLOWANCE_CHARGE[{ sy-tabix }]-REASON_CODE| ).
    ENDLOOP.
    LOOP AT ms_invoice-t_line INTO ls_line.
      lv_line = sy-tabix.
      LOOP AT ls_line-t_allowance_charge INTO ls_line_charge WHERE charge = abap_true.
        code( list = zabapdoc_cl_adoc_einv_code=>list-charge_reason code = ls_line_charge-reason_code rule = `BR-CL-20` term = `BT-145`
              path = |{ line_path( lv_line ) }-T_ALLOWANCE_CHARGE[{ sy-tabix }]-REASON_CODE| ).
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

  METHOD br_cl_21.

    DATA ls_line LIKE LINE OF ms_invoice-t_line.
    LOOP AT ms_invoice-t_line INTO ls_line.
      code( list = zabapdoc_cl_adoc_einv_code=>list-identifier_scheme code = ls_line-standard_id-scheme
            rule = `BR-CL-21` term = `BT-157-1` path = |{ line_path( sy-tabix ) }-STANDARD_ID-SCHEME| ).
    ENDLOOP.

  ENDMETHOD.

  METHOD br_cl_22.

    DATA ls_vat LIKE LINE OF ms_invoice-t_vat.
    LOOP AT ms_invoice-t_vat INTO ls_vat.
      code( list = zabapdoc_cl_adoc_einv_code=>list-exemption_reason code = to_upper( ls_vat-exemption_code )
            rule = `BR-CL-22` term = `BT-121` path = |T_VAT[{ sy-tabix }]-EXEMPTION_CODE| ).
    ENDLOOP.

  ENDMETHOD.

  METHOD br_cl_23.

    DATA ls_line LIKE LINE OF ms_invoice-t_line.
      DATA lv_line LIKE sy-tabix.
    LOOP AT ms_invoice-t_line INTO ls_line.
      lv_line = sy-tabix.
      code( list = zabapdoc_cl_adoc_einv_code=>list-unit code = ls_line-unit
            rule = `BR-CL-23` term = `BT-130` path = |{ line_path( lv_line ) }-UNIT| ).
      code( list = zabapdoc_cl_adoc_einv_code=>list-unit code = ls_line-price_base_unit
            rule = `BR-CL-23` term = `BT-150` path = |{ line_path( lv_line ) }-PRICE_BASE_UNIT| ).
    ENDLOOP.

  ENDMETHOD.

  METHOD br_cl_24.

    DATA ls_attachment LIKE LINE OF ms_invoice-t_attachment.
    LOOP AT ms_invoice-t_attachment INTO ls_attachment.
      code( list = zabapdoc_cl_adoc_einv_code=>list-mime_code code = ls_attachment-mime_code
            rule = `BR-CL-24` term = `BT-125-1` path = |T_ATTACHMENT[{ sy-tabix }]-MIME_CODE| ).
    ENDLOOP.

  ENDMETHOD.

  METHOD br_cl_25.

    code( list = zabapdoc_cl_adoc_einv_code=>list-electronic_address_scheme code = ms_invoice-seller-electronic_address-scheme
          rule = `BR-CL-25` term = `BT-34-1` path = `SELLER-ELECTRONIC_ADDRESS-SCHEME` ).
    code( list = zabapdoc_cl_adoc_einv_code=>list-electronic_address_scheme code = ms_invoice-buyer-electronic_address-scheme
          rule = `BR-CL-25` term = `BT-49-1` path = `BUYER-ELECTRONIC_ADDRESS-SCHEME` ).

  ENDMETHOD.

  METHOD br_cl_26.

    code( list = zabapdoc_cl_adoc_einv_code=>list-identifier_scheme code = ms_invoice-delivery-location_id-scheme
          rule = `BR-CL-26` term = `BT-71-1` path = `DELIVERY-LOCATION_ID-SCHEME` ).

  ENDMETHOD.

  METHOD uses.

    DATA temp252 LIKE sy-subrc.
    DATA temp83 LIKE sy-subrc.
    DATA temp6 TYPE xsdboolean.
    READ TABLE ms_invoice-t_line WITH KEY vat_category = category TRANSPORTING NO FIELDS.
    temp252 = sy-subrc.
    READ TABLE ms_invoice-t_allowance_charge WITH KEY vat_category = category TRANSPORTING NO FIELDS.
    temp83 = sy-subrc.
    temp6 = boolc( temp252 = 0
OR temp83 = 0 ).
    result = temp6.

  ENDMETHOD.

  METHOD cat_breakdown.

    DATA temp253 LIKE sy-subrc.
    DATA lv_rows TYPE i.
    READ TABLE ms_invoice-t_vat WITH KEY category = category TRANSPORTING NO FIELDS.
    temp253 = sy-subrc.
    IF uses( category ) = abap_true AND NOT temp253 = 0.
      add( rule = rule term = `BG-23` path = `T_VAT`
           text = |The VAT category { category } is used, but the VAT breakdown has no row for it.| ).
    ENDIF.

    lv_rows = 0.
    LOOP AT ms_invoice-t_vat TRANSPORTING NO FIELDS WHERE category = category.
      lv_rows = lv_rows + 1.
    ENDLOOP.
    IF single = abap_true AND lv_rows > 1.
      add( rule = rule term = `BG-23` path = `T_VAT`
           text = |The VAT breakdown has { lv_rows } rows for the VAT category { category }, it takes exactly one.| ).
    ENDIF.

  ENDMETHOD.

  METHOD cat_identifiers.

    DATA temp254 TYPE abap_bool.
        DATA temp84 LIKE sy-subrc.
        DATA temp7 TYPE xsdboolean.
        DATA temp85 LIKE sy-subrc.
        DATA temp8 TYPE xsdboolean.
        DATA temp86 LIKE sy-subrc.
        DATA temp9 TYPE xsdboolean.
    DATA lv_used LIKE temp254.
    DATA lv_seller TYPE abap_bool.
    DATA temp10 TYPE xsdboolean.
    DATA temp255 TYPE abap_bool.
        DATA temp11 TYPE xsdboolean.
        DATA temp12 TYPE xsdboolean.
        DATA temp13 TYPE xsdboolean.
        DATA temp14 TYPE xsdboolean.
    DATA lv_ok LIKE temp255.
      DATA temp256 TYPE string.
    CASE what.
      WHEN `LINE`.
        READ TABLE ms_invoice-t_line WITH KEY vat_category = category TRANSPORTING NO FIELDS.
        temp84 = sy-subrc.
        temp7 = boolc( temp84 = 0 ).
        temp254 = temp7.
      WHEN `ALLOWANCE`.
        READ TABLE ms_invoice-t_allowance_charge WITH KEY charge = abap_false vat_category = category TRANSPORTING NO FIELDS.
        temp85 = sy-subrc.
        temp8 = boolc( temp85 = 0 ).
        temp254 = temp8.
      WHEN OTHERS.
        READ TABLE ms_invoice-t_allowance_charge WITH KEY charge = abap_true vat_category = category TRANSPORTING NO FIELDS.
        temp86 = sy-subrc.
        temp9 = boolc( temp86 = 0 ).
        temp254 = temp9.
    ENDCASE.
    lv_used = temp254.
    IF lv_used = abap_false.
      RETURN.
    ENDIF.

    temp10 = boolc( ms_invoice-seller-vat_id IS NOT INITIAL
OR ms_invoice-tax_representative-vat_id IS NOT INITIAL ).
    lv_seller = temp10.
    CASE ids.
      WHEN `VAT_TAX_REP`.
        temp11 = boolc( lv_seller = abap_true OR ms_invoice-seller-tax_id IS NOT INITIAL ).
        temp255 = temp11.
      WHEN `VAT_REP`.
        temp255 = lv_seller.
      WHEN `VAT_REP_BUYER`.
        temp12 = boolc( lv_seller = abap_true AND ms_invoice-buyer-vat_id IS NOT INITIAL ).
        temp255 = temp12.
      WHEN `VAT_REP_BUYER_LEGAL`.
        temp13 = boolc( lv_seller = abap_true AND ( ms_invoice-buyer-vat_id IS NOT INITIAL OR ms_invoice-buyer-legal_id-id IS NOT INITIAL ) ).
        temp255 = temp13.
      WHEN OTHERS.
        temp14 = boolc( lv_seller = abap_false AND ms_invoice-buyer-vat_id IS INITIAL ).
        temp255 = temp14.
    ENDCASE.
    lv_ok = temp255.
    IF lv_ok = abap_false.
      IF ids = `NONE`.
        temp256 = |With the VAT category { category } no VAT identifier may be given.|.
      ELSE.
        temp256 = |The VAT category { category } asks for VAT identifiers the invoice does not have.|.
      ENDIF.
      add( rule = rule term = `BT-31` path = `SELLER-VAT_ID`
           text = temp256 ).
    ENDIF.

  ENDMETHOD.

  METHOD cat_rate.

    TYPES:
      BEGIN OF ty_s_item,
        path TYPE string,
        rate TYPE zabapdoc_cl_adoc_einv=>ty_percent,
      END OF ty_s_item.
    TYPES temp1 TYPE STANDARD TABLE OF ty_s_item WITH DEFAULT KEY.
DATA lt_item TYPE temp1.
      DATA ls_line LIKE LINE OF ms_invoice-t_line.
        DATA temp257 TYPE ty_s_item.
      DATA ls_charge LIKE LINE OF ms_invoice-t_allowance_charge.
        DATA temp15 TYPE xsdboolean.
          DATA temp258 TYPE ty_s_item.
    DATA ls_item LIKE LINE OF lt_item.
      DATA temp259 TYPE abap_bool.
          DATA temp16 TYPE xsdboolean.
          DATA temp17 TYPE xsdboolean.
          DATA temp18 TYPE xsdboolean.
      DATA lv_ok LIKE temp259.

    IF what = `LINE`.
      LOOP AT ms_invoice-t_line INTO ls_line WHERE vat_category = category.
        CLEAR temp257.
        temp257-path = |{ line_path( sy-tabix ) }-VAT_RATE|.
        temp257-rate = ls_line-vat_rate.
        INSERT temp257 INTO TABLE lt_item.
      ENDLOOP.
    ELSE.
      LOOP AT ms_invoice-t_allowance_charge INTO ls_charge WHERE vat_category = category.
        temp15 = boolc( what = `CHARGE` ).
        IF temp15 = ls_charge-charge.
          CLEAR temp258.
          temp258-path = |T_ALLOWANCE_CHARGE[{ sy-tabix }]-VAT_RATE|.
          temp258-rate = ls_charge-vat_rate.
          INSERT temp258 INTO TABLE lt_item.
        ENDIF.
      ENDLOOP.
    ENDIF.

    LOOP AT lt_item INTO ls_item.
      CASE mode.
        WHEN `POSITIVE`.
          temp16 = boolc( ls_item-rate > 0 ).
          temp259 = temp16.
        WHEN `NOT_NEGATIVE`.
          temp17 = boolc( ls_item-rate >= 0 ).
          temp259 = temp17.
        WHEN OTHERS.
          temp18 = boolc( ls_item-rate = 0 ).
          temp259 = temp18.
      ENDCASE.
      lv_ok = temp259.
      IF lv_ok = abap_false.
        add( rule = rule term = term path = ls_item-path
             text = |The VAT rate { ls_item-rate } does not fit the VAT category { category }.| ).
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD cat_taxable.

    DATA ls_vat LIKE LINE OF ms_invoice-t_vat.
      DATA lv_row LIKE sy-tabix.
      DATA temp260 TYPE zabapdoc_cl_adoc_einv=>ty_amount.
      DATA temp87 TYPE zabapdoc_cl_adoc_einv=>ty_amount.
      DATA sum LIKE temp87.
      DATA line LIKE LINE OF ms_invoice-t_line.
      DATA lv_expected LIKE temp260.
      DATA ls_charge LIKE LINE OF ms_invoice-t_allowance_charge.
        DATA temp261 TYPE zabapdoc_cl_adoc_einv=>ty_amount.
    LOOP AT ms_invoice-t_vat INTO ls_vat WHERE category = category.
      lv_row = sy-tabix.
      temp87 = 0.
      sum = temp87.
      LOOP AT ms_invoice-t_line INTO line WHERE vat_category = category AND vat_rate = ls_vat-rate.
        sum = sum + line-net_amount.
      ENDLOOP.
      temp260 = sum.
      lv_expected = temp260.
      LOOP AT ms_invoice-t_allowance_charge INTO ls_charge
           WHERE vat_category = category AND vat_rate = ls_vat-rate.
        IF ls_charge-charge = abap_true.
          temp261 = lv_expected + ls_charge-amount.
        ELSE.
          temp261 = lv_expected - ls_charge-amount.
        ENDIF.
        lv_expected = temp261.
      ENDLOOP.
      sum_differs( rule = rule term = `BT-116` path = |T_VAT[{ lv_row }]-TAXABLE_AMOUNT|
                   expected = lv_expected
                   actual   = ls_vat-taxable_amount
                   what     = |The taxable amount of the VAT category { category } at { ls_vat-rate } %| ).
    ENDLOOP.

  ENDMETHOD.

  METHOD cat_tax.

    DATA ls_vat LIKE LINE OF ms_invoice-t_vat.
    LOOP AT ms_invoice-t_vat INTO ls_vat WHERE category = category.
      IF zero = abap_false.
        tax_amount( rule = rule path = |T_VAT[{ sy-tabix }]-TAX_AMOUNT| vat = ls_vat ).
      ELSE.
        sum_differs( rule = rule term = `BT-117` path = |T_VAT[{ sy-tabix }]-TAX_AMOUNT|
                     expected = 0
                     actual   = ls_vat-tax_amount
                     what     = |The tax amount of the VAT category { category }| ).
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD cat_exemption.

    DATA ls_vat LIKE LINE OF ms_invoice-t_vat.
      DATA lv_given TYPE abap_bool.
      DATA temp19 TYPE xsdboolean.
    LOOP AT ms_invoice-t_vat INTO ls_vat WHERE category = category.
      temp19 = boolc( ls_vat-exemption_reason IS NOT INITIAL OR ls_vat-exemption_code IS NOT INITIAL ).
      lv_given = temp19.
      IF required = abap_true AND lv_given = abap_false.
        add( rule = rule term = `BT-120` path = |T_VAT[{ sy-tabix }]-EXEMPTION_REASON|
             text = |The VAT category { category } asks for an exemption reason or its code.| ).
      ELSEIF required = abap_false AND lv_given = abap_true.
        add( rule = rule term = `BT-120` path = |T_VAT[{ sy-tabix }]-EXEMPTION_REASON|
             text = |With the VAT category { category } no exemption reason or code may be given.| ).
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD ic_delivery_date.

    IF     uses( `K` ) = abap_true AND ms_invoice-delivery-date IS INITIAL
       AND ms_invoice-period_start IS INITIAL AND ms_invoice-period_end IS INITIAL.
      add( rule = `BR-IC-11` term = `BT-72` path = `DELIVERY-DATE`
           text = `An intra-community supply has neither a delivery date nor an invoicing period.` ).
    ENDIF.

  ENDMETHOD.

  METHOD ic_delivery_country.

    IF uses( `K` ) = abap_true AND ms_invoice-delivery-address-country IS INITIAL.
      add( rule = `BR-IC-12` term = `BT-80` path = `DELIVERY-ADDRESS-COUNTRY`
           text = `An intra-community supply does not say to which country it is delivered.` ).
    ENDIF.

  ENDMETHOD.

  METHOD o_only.

    DATA temp262 LIKE sy-subrc.
    DATA lv_other LIKE abap_false.
      DATA temp263 TYPE string.
    READ TABLE ms_invoice-t_vat WITH KEY category = `O` TRANSPORTING NO FIELDS.
    temp262 = sy-subrc.
    IF NOT temp262 = 0.
      RETURN.
    ENDIF.
    lv_other = abap_false.
    CASE what.
      WHEN `VAT`.
        LOOP AT ms_invoice-t_vat TRANSPORTING NO FIELDS WHERE category <> `O`.
          lv_other = abap_true.
        ENDLOOP.
      WHEN `LINE`.
        LOOP AT ms_invoice-t_line TRANSPORTING NO FIELDS WHERE vat_category <> `O`.
          lv_other = abap_true.
        ENDLOOP.
      WHEN `ALLOWANCE`.
        LOOP AT ms_invoice-t_allowance_charge TRANSPORTING NO FIELDS WHERE charge = abap_false AND vat_category <> `O`.
          lv_other = abap_true.
        ENDLOOP.
      WHEN OTHERS.
        LOOP AT ms_invoice-t_allowance_charge TRANSPORTING NO FIELDS WHERE charge = abap_true AND vat_category <> `O`.
          lv_other = abap_true.
        ENDLOOP.
    ENDCASE.
    IF lv_other = abap_true.
      CASE what.
        WHEN `VAT`.
          temp263 = `T_VAT`.
        WHEN `LINE`.
          temp263 = `T_LINE`.
        WHEN OTHERS.
          temp263 = `T_ALLOWANCE_CHARGE`.
      ENDCASE.
      add( rule = rule term = `BG-23` path = temp263
           text = `Not subject to VAT (O) does not go together with another VAT category.` ).
    ENDIF.

  ENDMETHOD.

  METHOD b_domestic.

    IF     uses( `B` ) = abap_true
       AND ( ms_invoice-seller-address-country <> `IT` OR ms_invoice-buyer-address-country <> `IT` ).
      add( rule = `BR-B-01` term = `BT-151` path = `T_LINE`
           text = `Split payment (B) is for invoices from Italy to Italy only.` ).
    ENDIF.

  ENDMETHOD.

  METHOD b_not_standard.

    IF uses( `B` ) = abap_true AND uses( `S` ) = abap_true.
      add( rule = `BR-B-02` term = `BT-151` path = `T_LINE`
           text = `Split payment (B) does not go together with the VAT category S.` ).
    ENDIF.

  ENDMETHOD.

  METHOD br_s_01.

    cat_breakdown( category = `S` rule = `BR-S-01` ).

  ENDMETHOD.

  METHOD br_s_02.

    cat_identifiers( category = `S` rule = `BR-S-02` what = `LINE` ids = `VAT_TAX_REP` ).

  ENDMETHOD.

  METHOD br_s_03.

    cat_identifiers( category = `S` rule = `BR-S-03` what = `ALLOWANCE` ids = `VAT_TAX_REP` ).

  ENDMETHOD.

  METHOD br_s_04.

    cat_identifiers( category = `S` rule = `BR-S-04` what = `CHARGE` ids = `VAT_TAX_REP` ).

  ENDMETHOD.

  METHOD br_s_05.

    cat_rate( category = `S` rule = `BR-S-05` what = `LINE` term = `BT-152` mode = `POSITIVE` ).

  ENDMETHOD.

  METHOD br_s_06.

    cat_rate( category = `S` rule = `BR-S-06` what = `ALLOWANCE` term = `BT-96` mode = `POSITIVE` ).

  ENDMETHOD.

  METHOD br_s_07.

    cat_rate( category = `S` rule = `BR-S-07` what = `CHARGE` term = `BT-103` mode = `POSITIVE` ).

  ENDMETHOD.

  METHOD br_s_08.

    cat_taxable( category = `S` rule = `BR-S-08` ).

  ENDMETHOD.

  METHOD br_s_09.

    cat_tax( category = `S` rule = `BR-S-09` zero = abap_false ).

  ENDMETHOD.

  METHOD br_s_10.

    cat_exemption( category = `S` rule = `BR-S-10` required = abap_false ).

  ENDMETHOD.

  METHOD br_z_01.

    cat_breakdown( category = `Z` rule = `BR-Z-01` single = abap_true ).

  ENDMETHOD.

  METHOD br_z_02.

    cat_identifiers( category = `Z` rule = `BR-Z-02` what = `LINE` ids = `VAT_TAX_REP` ).

  ENDMETHOD.

  METHOD br_z_03.

    cat_identifiers( category = `Z` rule = `BR-Z-03` what = `ALLOWANCE` ids = `VAT_TAX_REP` ).

  ENDMETHOD.

  METHOD br_z_04.

    cat_identifiers( category = `Z` rule = `BR-Z-04` what = `CHARGE` ids = `VAT_TAX_REP` ).

  ENDMETHOD.

  METHOD br_z_05.

    cat_rate( category = `Z` rule = `BR-Z-05` what = `LINE` term = `BT-152` mode = `ZERO` ).

  ENDMETHOD.

  METHOD br_z_06.

    cat_rate( category = `Z` rule = `BR-Z-06` what = `ALLOWANCE` term = `BT-96` mode = `ZERO` ).

  ENDMETHOD.

  METHOD br_z_07.

    cat_rate( category = `Z` rule = `BR-Z-07` what = `CHARGE` term = `BT-103` mode = `ZERO` ).

  ENDMETHOD.

  METHOD br_z_08.

    cat_taxable( category = `Z` rule = `BR-Z-08` ).

  ENDMETHOD.

  METHOD br_z_09.

    cat_tax( category = `Z` rule = `BR-Z-09` zero = abap_true ).

  ENDMETHOD.

  METHOD br_z_10.

    cat_exemption( category = `Z` rule = `BR-Z-10` required = abap_false ).

  ENDMETHOD.

  METHOD br_e_01.

    cat_breakdown( category = `E` rule = `BR-E-01` single = abap_true ).

  ENDMETHOD.

  METHOD br_e_02.

    cat_identifiers( category = `E` rule = `BR-E-02` what = `LINE` ids = `VAT_TAX_REP` ).

  ENDMETHOD.

  METHOD br_e_03.

    cat_identifiers( category = `E` rule = `BR-E-03` what = `ALLOWANCE` ids = `VAT_TAX_REP` ).

  ENDMETHOD.

  METHOD br_e_04.

    cat_identifiers( category = `E` rule = `BR-E-04` what = `CHARGE` ids = `VAT_TAX_REP` ).

  ENDMETHOD.

  METHOD br_e_05.

    cat_rate( category = `E` rule = `BR-E-05` what = `LINE` term = `BT-152` mode = `ZERO` ).

  ENDMETHOD.

  METHOD br_e_06.

    cat_rate( category = `E` rule = `BR-E-06` what = `ALLOWANCE` term = `BT-96` mode = `ZERO` ).

  ENDMETHOD.

  METHOD br_e_07.

    cat_rate( category = `E` rule = `BR-E-07` what = `CHARGE` term = `BT-103` mode = `ZERO` ).

  ENDMETHOD.

  METHOD br_e_08.

    cat_taxable( category = `E` rule = `BR-E-08` ).

  ENDMETHOD.

  METHOD br_e_09.

    cat_tax( category = `E` rule = `BR-E-09` zero = abap_true ).

  ENDMETHOD.

  METHOD br_e_10.

    cat_exemption( category = `E` rule = `BR-E-10` required = abap_true ).

  ENDMETHOD.

  METHOD br_ae_01.

    cat_breakdown( category = `AE` rule = `BR-AE-01` single = abap_true ).

  ENDMETHOD.

  METHOD br_ae_02.

    cat_identifiers( category = `AE` rule = `BR-AE-02` what = `LINE` ids = `VAT_REP_BUYER_LEGAL` ).

  ENDMETHOD.

  METHOD br_ae_03.

    cat_identifiers( category = `AE` rule = `BR-AE-03` what = `ALLOWANCE` ids = `VAT_REP_BUYER_LEGAL` ).

  ENDMETHOD.

  METHOD br_ae_04.

    cat_identifiers( category = `AE` rule = `BR-AE-04` what = `CHARGE` ids = `VAT_REP_BUYER_LEGAL` ).

  ENDMETHOD.

  METHOD br_ae_05.

    cat_rate( category = `AE` rule = `BR-AE-05` what = `LINE` term = `BT-152` mode = `ZERO` ).

  ENDMETHOD.

  METHOD br_ae_06.

    cat_rate( category = `AE` rule = `BR-AE-06` what = `ALLOWANCE` term = `BT-96` mode = `ZERO` ).

  ENDMETHOD.

  METHOD br_ae_07.

    cat_rate( category = `AE` rule = `BR-AE-07` what = `CHARGE` term = `BT-103` mode = `ZERO` ).

  ENDMETHOD.

  METHOD br_ae_08.

    cat_taxable( category = `AE` rule = `BR-AE-08` ).

  ENDMETHOD.

  METHOD br_ae_09.

    cat_tax( category = `AE` rule = `BR-AE-09` zero = abap_true ).

  ENDMETHOD.

  METHOD br_ae_10.

    cat_exemption( category = `AE` rule = `BR-AE-10` required = abap_true ).

  ENDMETHOD.

  METHOD br_ic_01.

    cat_breakdown( category = `K` rule = `BR-IC-01` single = abap_true ).

  ENDMETHOD.

  METHOD br_ic_02.

    cat_identifiers( category = `K` rule = `BR-IC-02` what = `LINE` ids = `VAT_REP_BUYER` ).

  ENDMETHOD.

  METHOD br_ic_03.

    cat_identifiers( category = `K` rule = `BR-IC-03` what = `ALLOWANCE` ids = `VAT_REP_BUYER` ).

  ENDMETHOD.

  METHOD br_ic_04.

    cat_identifiers( category = `K` rule = `BR-IC-04` what = `CHARGE` ids = `VAT_REP_BUYER` ).

  ENDMETHOD.

  METHOD br_ic_05.

    cat_rate( category = `K` rule = `BR-IC-05` what = `LINE` term = `BT-152` mode = `ZERO` ).

  ENDMETHOD.

  METHOD br_ic_06.

    cat_rate( category = `K` rule = `BR-IC-06` what = `ALLOWANCE` term = `BT-96` mode = `ZERO` ).

  ENDMETHOD.

  METHOD br_ic_07.

    cat_rate( category = `K` rule = `BR-IC-07` what = `CHARGE` term = `BT-103` mode = `ZERO` ).

  ENDMETHOD.

  METHOD br_ic_08.

    cat_taxable( category = `K` rule = `BR-IC-08` ).

  ENDMETHOD.

  METHOD br_ic_09.

    cat_tax( category = `K` rule = `BR-IC-09` zero = abap_true ).

  ENDMETHOD.

  METHOD br_ic_10.

    cat_exemption( category = `K` rule = `BR-IC-10` required = abap_true ).

  ENDMETHOD.

  METHOD br_g_01.

    cat_breakdown( category = `G` rule = `BR-G-01` single = abap_true ).

  ENDMETHOD.

  METHOD br_g_02.

    cat_identifiers( category = `G` rule = `BR-G-02` what = `LINE` ids = `VAT_REP` ).

  ENDMETHOD.

  METHOD br_g_03.

    cat_identifiers( category = `G` rule = `BR-G-03` what = `ALLOWANCE` ids = `VAT_REP` ).

  ENDMETHOD.

  METHOD br_g_04.

    cat_identifiers( category = `G` rule = `BR-G-04` what = `CHARGE` ids = `VAT_REP` ).

  ENDMETHOD.

  METHOD br_g_05.

    cat_rate( category = `G` rule = `BR-G-05` what = `LINE` term = `BT-152` mode = `ZERO` ).

  ENDMETHOD.

  METHOD br_g_06.

    cat_rate( category = `G` rule = `BR-G-06` what = `ALLOWANCE` term = `BT-96` mode = `ZERO` ).

  ENDMETHOD.

  METHOD br_g_07.

    cat_rate( category = `G` rule = `BR-G-07` what = `CHARGE` term = `BT-103` mode = `ZERO` ).

  ENDMETHOD.

  METHOD br_g_08.

    cat_taxable( category = `G` rule = `BR-G-08` ).

  ENDMETHOD.

  METHOD br_g_09.

    cat_tax( category = `G` rule = `BR-G-09` zero = abap_true ).

  ENDMETHOD.

  METHOD br_g_10.

    cat_exemption( category = `G` rule = `BR-G-10` required = abap_true ).

  ENDMETHOD.

  METHOD br_o_01.

    cat_breakdown( category = `O` rule = `BR-O-01` single = abap_true ).

  ENDMETHOD.

  METHOD br_o_02.

    cat_identifiers( category = `O` rule = `BR-O-02` what = `LINE` ids = `NONE` ).

  ENDMETHOD.

  METHOD br_o_03.

    cat_identifiers( category = `O` rule = `BR-O-03` what = `ALLOWANCE` ids = `NONE` ).

  ENDMETHOD.

  METHOD br_o_04.

    cat_identifiers( category = `O` rule = `BR-O-04` what = `CHARGE` ids = `NONE` ).

  ENDMETHOD.

  METHOD br_o_05.

    cat_rate( category = `O` rule = `BR-O-05` what = `LINE` term = `BT-152` mode = `NONE` ).

  ENDMETHOD.

  METHOD br_o_06.

    cat_rate( category = `O` rule = `BR-O-06` what = `ALLOWANCE` term = `BT-96` mode = `NONE` ).

  ENDMETHOD.

  METHOD br_o_07.

    cat_rate( category = `O` rule = `BR-O-07` what = `CHARGE` term = `BT-103` mode = `NONE` ).

  ENDMETHOD.

  METHOD br_o_08.

    cat_taxable( category = `O` rule = `BR-O-08` ).

  ENDMETHOD.

  METHOD br_o_09.

    cat_tax( category = `O` rule = `BR-O-09` zero = abap_true ).

  ENDMETHOD.

  METHOD br_o_10.

    cat_exemption( category = `O` rule = `BR-O-10` required = abap_true ).

  ENDMETHOD.

  METHOD br_af_01.

    cat_breakdown( category = `L` rule = `BR-AF-01` ).

  ENDMETHOD.

  METHOD br_af_02.

    cat_identifiers( category = `L` rule = `BR-AF-02` what = `LINE` ids = `VAT_TAX_REP` ).

  ENDMETHOD.

  METHOD br_af_03.

    cat_identifiers( category = `L` rule = `BR-AF-03` what = `ALLOWANCE` ids = `VAT_TAX_REP` ).

  ENDMETHOD.

  METHOD br_af_04.

    cat_identifiers( category = `L` rule = `BR-AF-04` what = `CHARGE` ids = `VAT_TAX_REP` ).

  ENDMETHOD.

  METHOD br_af_05.

    cat_rate( category = `L` rule = `BR-AF-05` what = `LINE` term = `BT-152` mode = `NOT_NEGATIVE` ).

  ENDMETHOD.

  METHOD br_af_06.

    cat_rate( category = `L` rule = `BR-AF-06` what = `ALLOWANCE` term = `BT-96` mode = `NOT_NEGATIVE` ).

  ENDMETHOD.

  METHOD br_af_07.

    cat_rate( category = `L` rule = `BR-AF-07` what = `CHARGE` term = `BT-103` mode = `NOT_NEGATIVE` ).

  ENDMETHOD.

  METHOD br_af_08.

    cat_taxable( category = `L` rule = `BR-AF-08` ).

  ENDMETHOD.

  METHOD br_af_09.

    cat_tax( category = `L` rule = `BR-AF-09` zero = abap_false ).

  ENDMETHOD.

  METHOD br_af_10.

    cat_exemption( category = `L` rule = `BR-AF-10` required = abap_false ).

  ENDMETHOD.

  METHOD br_ag_01.

    cat_breakdown( category = `M` rule = `BR-AG-01` ).

  ENDMETHOD.

  METHOD br_ag_02.

    cat_identifiers( category = `M` rule = `BR-AG-02` what = `LINE` ids = `VAT_TAX_REP` ).

  ENDMETHOD.

  METHOD br_ag_03.

    cat_identifiers( category = `M` rule = `BR-AG-03` what = `ALLOWANCE` ids = `VAT_TAX_REP` ).

  ENDMETHOD.

  METHOD br_ag_04.

    cat_identifiers( category = `M` rule = `BR-AG-04` what = `CHARGE` ids = `VAT_TAX_REP` ).

  ENDMETHOD.

  METHOD br_ag_05.

    cat_rate( category = `M` rule = `BR-AG-05` what = `LINE` term = `BT-152` mode = `NOT_NEGATIVE` ).

  ENDMETHOD.

  METHOD br_ag_06.

    cat_rate( category = `M` rule = `BR-AG-06` what = `ALLOWANCE` term = `BT-96` mode = `NOT_NEGATIVE` ).

  ENDMETHOD.

  METHOD br_ag_07.

    cat_rate( category = `M` rule = `BR-AG-07` what = `CHARGE` term = `BT-103` mode = `NOT_NEGATIVE` ).

  ENDMETHOD.

  METHOD br_ag_08.

    cat_taxable( category = `M` rule = `BR-AG-08` ).

  ENDMETHOD.

  METHOD br_ag_09.

    cat_tax( category = `M` rule = `BR-AG-09` zero = abap_false ).

  ENDMETHOD.

  METHOD br_ag_10.

    cat_exemption( category = `M` rule = `BR-AG-10` required = abap_false ).

  ENDMETHOD.

  METHOD br_ic_11.

    ic_delivery_date( ).

  ENDMETHOD.

  METHOD br_ic_12.

    ic_delivery_country( ).

  ENDMETHOD.

  METHOD br_o_11.

    o_only( rule = `BR-O-11` what = `VAT` ).

  ENDMETHOD.

  METHOD br_o_12.

    o_only( rule = `BR-O-12` what = `LINE` ).

  ENDMETHOD.

  METHOD br_o_13.

    o_only( rule = `BR-O-13` what = `ALLOWANCE` ).

  ENDMETHOD.

  METHOD br_o_14.

    o_only( rule = `BR-O-14` what = `CHARGE` ).

  ENDMETHOD.

  METHOD br_b_01.

    b_domestic( ).

  ENDMETHOD.

  METHOD br_b_02.

    b_not_standard( ).

  ENDMETHOD.

ENDCLASS.
