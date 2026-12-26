"! <p class="shorttext synchronized">einvoice - a sample invoice</p>
"! A sample invoice to try the classes with - see invoice( )
CLASS zabapdoc_cl_adoc_einv_demo DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    "! A complete invoice to try the classes with: seller and buyer with address,
    "! contact and electronic address, an order reference, a delivery date, three lines
    "! at 19 % and 7 %, a discount and a freight charge on the document, a SEPA credit
    "! transfer and payment terms. The amounts are those of calculate( ). It breaks no
    "! rule of EN 16931 or of XRechnung, so write( ) makes a valid file of it in every
    "! profile. The data is made up.
    "! @parameter result | the invoice
    CLASS-METHODS invoice
      RETURNING
        VALUE(result) TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.

  PROTECTED SECTION.

  PRIVATE SECTION.

ENDCLASS.


CLASS zabapdoc_cl_adoc_einv_demo IMPLEMENTATION.

  METHOD invoice.

    DATA temp4 TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA temp1 TYPE zabapdoc_cl_adoc_einv=>ty_t_note.
    DATA temp2 LIKE LINE OF temp1.
    DATA temp8 TYPE zabapdoc_cl_adoc_einv=>ty_t_account.
    DATA temp9 LIKE LINE OF temp8.
    DATA temp3 TYPE zabapdoc_cl_adoc_einv=>ty_t_allowance_charge.
    DATA temp5 LIKE LINE OF temp3.
    DATA temp6 TYPE zabapdoc_cl_adoc_einv=>ty_t_line.
    DATA temp7 LIKE LINE OF temp6.
    CLEAR temp4.
    temp4-number = `RE-2027-0100`.
    temp4-issue_date = `20270301`.
    temp4-type_code = zabapdoc_cl_adoc_einv=>type_codes-invoice.
    temp4-currency = `EUR`.
    temp4-due_date = `20270331`.
    temp4-buyer_reference = `04011000-12345-34`.
    temp4-order_ref = `PO-2027-0042`.
    CLEAR temp1.
    temp2-text = `Thank you for your order.`.
    INSERT temp2 INTO TABLE temp1.
    temp4-t_note = temp1.
    CLEAR temp4-seller.
    temp4-seller-name = `ACME GmbH`.
    temp4-seller-vat_id = `DE123456789`.
    CLEAR temp4-seller-legal_id.
    temp4-seller-legal_id-id = `HRB 12345`.
    CLEAR temp4-seller-electronic_address.
    temp4-seller-electronic_address-id = `invoice@acme.example`.
    temp4-seller-electronic_address-scheme = `EM`.
    CLEAR temp4-seller-address.
    temp4-seller-address-line1 = `Example Street 1`.
    temp4-seller-address-city = `Berlin`.
    temp4-seller-address-post_code = `10115`.
    temp4-seller-address-country = `DE`.
    CLEAR temp4-seller-contact.
    temp4-seller-contact-name = `Accounts receivable`.
    temp4-seller-contact-phone = `+49 30 1234567`.
    temp4-seller-contact-email = `ar@acme.example`.
    CLEAR temp4-buyer.
    temp4-buyer-name = `Example AG`.
    temp4-buyer-vat_id = `DE987654321`.
    CLEAR temp4-buyer-electronic_address.
    temp4-buyer-electronic_address-id = `invoices@example.example`.
    temp4-buyer-electronic_address-scheme = `EM`.
    CLEAR temp4-buyer-address.
    temp4-buyer-address-line1 = `Sample Road 2`.
    temp4-buyer-address-city = `Hamburg`.
    temp4-buyer-address-post_code = `20095`.
    temp4-buyer-address-country = `DE`.
    CLEAR temp4-delivery.
    temp4-delivery-date = `20270225`.
    CLEAR temp4-payment.
    temp4-payment-means_code = `58`.
    temp4-payment-remittance = `RE-2027-0100`.
    CLEAR temp8.
    temp9-id = `DE02120300000000202051`.
    temp9-name = `ACME GmbH`.
    INSERT temp9 INTO TABLE temp8.
    temp4-payment-t_account = temp8.
    temp4-payment-terms = `Payable within 30 days net`.
    CLEAR temp3.
    CLEAR temp5.
    temp5-charge = abap_false.
    temp5-amount = `18.00`.
    temp5-base_amount = `900.00`.
    temp5-percent = 2.
    temp5-vat_category = `S`.
    temp5-vat_rate = 19.
    temp5-reason = `Discount`.
    temp5-reason_code = `95`.
    INSERT temp5 INTO TABLE temp3.
    CLEAR temp5.
    temp5-charge = abap_true.
    temp5-amount = `15.00`.
    temp5-vat_category = `S`.
    temp5-vat_rate = 19.
    temp5-reason = `Freight`.
    temp5-reason_code = `FC`.
    INSERT temp5 INTO TABLE temp3.
    temp4-t_allowance_charge = temp3.
    CLEAR temp6.
    CLEAR temp7.
    temp7-id = `1`.
    temp7-name = `Pump`.
    temp7-description = `Centrifugal pump, stainless steel`.
    temp7-seller_item_id = `P-100`.
    temp7-quantity = 2.
    temp7-unit = `C62`.
    temp7-net_price = `450.00`.
    temp7-vat_category = `S`.
    temp7-vat_rate = 19.
    INSERT temp7 INTO TABLE temp6.
    CLEAR temp7.
    temp7-id = `2`.
    temp7-name = `Installation`.
    temp7-quantity = 3.
    temp7-unit = `HUR`.
    temp7-net_price = `85.00`.
    temp7-vat_category = `S`.
    temp7-vat_rate = 19.
    INSERT temp7 INTO TABLE temp6.
    CLEAR temp7.
    temp7-id = `3`.
    temp7-name = `Operating manual`.
    temp7-quantity = 1.
    temp7-unit = `C62`.
    temp7-net_price = `24.90`.
    temp7-vat_category = `S`.
    temp7-vat_rate = 7.
    INSERT temp7 INTO TABLE temp6.
    temp4-t_line = temp6.
    result = zabapdoc_cl_adoc_einv=>calculate( temp4 ).

  ENDMETHOD.

ENDCLASS.
