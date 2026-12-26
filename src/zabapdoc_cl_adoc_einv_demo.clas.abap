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

    result = zabapdoc_cl_adoc_einv=>calculate( VALUE #(
      number             = `RE-2027-0100`
      issue_date         = `20270301`
      type_code          = zabapdoc_cl_adoc_einv=>type_codes-invoice
      currency           = `EUR`
      due_date           = `20270331`
      buyer_reference    = `04011000-12345-34`
      order_ref          = `PO-2027-0042`
      t_note             = VALUE #( ( text = `Thank you for your order.` ) )
      seller             = VALUE #(
        name               = `ACME GmbH`
        vat_id             = `DE123456789`
        legal_id           = VALUE #( id = `HRB 12345` )
        electronic_address = VALUE #( id = `invoice@acme.example` scheme = `EM` )
        address            = VALUE #( line1 = `Example Street 1` city = `Berlin` post_code = `10115` country = `DE` )
        contact            = VALUE #( name  = `Accounts receivable` phone = `+49 30 1234567`
                                      email = `ar@acme.example` ) )
      buyer              = VALUE #(
        name               = `Example AG`
        vat_id             = `DE987654321`
        electronic_address = VALUE #( id = `invoices@example.example` scheme = `EM` )
        address            = VALUE #( line1 = `Sample Road 2` city = `Hamburg` post_code = `20095` country = `DE` ) )
      delivery           = VALUE #( date = `20270225` )
      payment            = VALUE #( means_code = `58`
                                    remittance = `RE-2027-0100`
                                    t_account  = VALUE #( ( id = `DE02120300000000202051` name = `ACME GmbH` ) )
                                    terms      = `Payable within 30 days net` )
      t_allowance_charge = VALUE #(
        ( charge = abap_false amount = `18.00` base_amount = `900.00` percent = 2
          vat_category = `S` vat_rate = 19 reason = `Discount` reason_code = `95` )
        ( charge = abap_true amount = `15.00`
          vat_category = `S` vat_rate = 19 reason = `Freight` reason_code = `FC` ) )
      t_line             = VALUE #(
        ( id = `1` name = `Pump` description = `Centrifugal pump, stainless steel` seller_item_id = `P-100`
          quantity = 2 unit = `C62` net_price = `450.00` vat_category = `S` vat_rate = 19 )
        ( id = `2` name = `Installation` quantity = 3 unit = `HUR` net_price = `85.00`
          vat_category = `S` vat_rate = 19 )
        ( id = `3` name = `Operating manual` quantity = 1 unit = `C62` net_price = `24.90`
          vat_category = `S` vat_rate = 7 ) ) ) ).

  ENDMETHOD.

ENDCLASS.
