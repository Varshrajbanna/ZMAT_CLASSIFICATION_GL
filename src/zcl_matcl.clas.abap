CLASS zcl_matcl DEFINITION
  PUBLIC
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_http_service_extension .
    INTERFACES if_oo_adt_classrun.

    CLASS-METHODS create_product_classification
      IMPORTING
                iv_product         TYPE string
                taxkid             TYPE string
      RETURNING VALUE(statusretun) TYPE string.

    CLASS-METHODS create_product_classifi_new
      IMPORTING
                iv_product         TYPE string
                taxkid             TYPE string
      RETURNING VALUE(statusretun) TYPE string.


    CLASS-METHODS create_product_classifi
      IMPORTING
                iv_product         TYPE string
                taxkid             TYPE string
      RETURNING VALUE(statusretun) TYPE string.

    CLASS-METHODS create_product_classifi_neww
      IMPORTING
                iv_product         TYPE string
                taxkid             TYPE string
      RETURNING VALUE(statusretun) TYPE string.

    CLASS-METHODS : create_system_uuid
      RETURNING VALUE(uuid) TYPE sysuuid_x16.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_MATCL IMPLEMENTATION.


  METHOD if_http_service_extension~handle_request.
  ENDMETHOD.


  METHOD create_product_classification.

    SELECT *
      FROM zmat_classification WITH PRIVILEGED ACCESS
      WHERE taskidno = @taxkid
      INTO TABLE @DATA(lt_classdata).

    IF lt_classdata IS INITIAL.
      RETURN.
    ENDIF.

    TRY.
        DATA(destination) =
          cl_soap_destination_provider=>create_by_comm_arrangement(
            comm_scenario  = 'ZCS_PRODUCTCL'
            service_id     = 'ZPRODUCTREP_SPRX'
            comm_system_id = 'ZMATCL' ).

      CATCH cx_soap_destination_error INTO DATA(lx_destination).
        RETURN.
    ENDTRY.

    TRY.
        DATA(proxy) = NEW zmatcco_product_mdmbulk_replic( destination = destination ).
        DATA(request) = VALUE zmatcproduct_mdmbulk_replicat1( ).
        DATA : referenceid TYPE sysuuid_x16.
        referenceid = create_system_uuid( ).
        request-product_mdmbulk_replicate_requ-message_header-id-content = referenceid.
        request-product_mdmbulk_replicate_requ-message_header-sender_business_system_id = '12345'.

        DATA(lt_classification) =
          VALUE zmatcclassification_tab(
            FOR ls_class IN lt_classdata
            (
              class_assignment = VALUE #(
                (
                  class_type = ls_class-classtype
                  class_assignment = VALUE #(
                    (
                      action_code = ls_class-clactioncode
                      class       = ls_class-class
                      clfn_status = ls_class-clstatus
                      std_class   = ls_class-clstdclass
                    )
                  )
                  class_assignment_list_complete = abap_true
                )
              )
              characteristic_valuation = VALUE #(
                (
                  class_type = ls_class-classtype
                  characteristic_valuation_list = abap_true
                  characteristic_valuation = VALUE #(
                    (
                      action_code = ls_class-clactioncode
                      characteristic = 'VM'
                      charc_value = '01'
                      charc_value_interval_type = '1'
                    )
                  )
                )
              )
            )
          ).

        APPEND INITIAL LINE TO request-product_mdmbulk_replicate_requ-product_mdmreplicate_request_m ASSIGNING FIELD-SYMBOL(<fs_product>).
        <fs_product>-message_header-id-content = create_system_uuid( ).
        <fs_product>-message_header-sender_business_system_id = '12345'.
        <fs_product>-product-anpcode = '04'.
        <fs_product>-product-classification = lt_classification.

        proxy->product_mdmbulk_replicate_requ(
          EXPORTING
            input = request ).
        COMMIT WORK.
      CATCH cx_ai_system_fault INTO DATA(lx_fault).
    ENDTRY.
  ENDMETHOD.


  METHOD if_oo_adt_classrun~main.

    TRY.
        DATA(destination) = cl_soap_destination_provider=>create_by_comm_arrangement(
                                  comm_scenario  = 'ZCS_PRODUCTCL'
                                 service_id     = 'ZPRODUCTREP_SPRX'
                                  comm_system_id = 'ZMATCL' ).
      CATCH cx_soap_destination_error INTO DATA(lv_catch).
    ENDTRY.
    DATA : referenceid TYPE sysuuid_x16.
    referenceid = create_system_uuid( ).
    TRY.
        DATA(proxy) = NEW zmatcco_product_mdmbulk_replic( destination = destination ).
        DATA(request) = VALUE zmatcproduct_mdmbulk_replicat1( ).
        request-product_mdmbulk_replicate_requ-message_header-id-content = referenceid.
        request-product_mdmbulk_replicate_requ-message_header-sender_business_system_id = '12345'.
        DATA(lt_class_items) = VALUE zmatcclass_assignment_tab(
          ( action_code = '04'
            class       = 'COALQUALITY'
            clfn_status = '1' )
      ).
        DATA(lt_charc_vals) = VALUE zmatccharacteristic_valuat_tab(
            ( action_code         = '04'
              characteristic         = 'VM'
              charc_value            = '3'
              charc_value_interval_type = '1' )
            ( action_code            = '04'
              characteristic         = 'ASH'
              charc_value            = '3'
              charc_value_interval_type = '1' )
        ).

        DATA(lt_classification) = VALUE zmatcclassification_tab(
            (
              class_assignment = VALUE #(
                  (
                    class_type                          = '001'
                    class_assignment_list_complete      = abap_true
                    class_assignment                    = lt_class_items
                  )
              )
              characteristic_valuation = VALUE #(
                  (
                    class_type                                    = '001'
                    characteristic_valuation_list = abap_true
                    characteristic_valuation                      = lt_charc_vals
                  )
              )
            )
        ).


        APPEND INITIAL LINE TO request-product_mdmbulk_replicate_requ-product_mdmreplicate_request_m ASSIGNING FIELD-SYMBOL(<fs_product>).

        <fs_product>-message_header-id-content          = create_system_uuid( ).
        <fs_product>-message_header-sender_business_system_id = '12345'.

        <fs_product>-product-reconciliation_period_counter = '1'.

        <fs_product>-product-change_ordinal_number_value = '1'.

        <fs_product>-product-product_internal_id         = '000000000200000295'."'000000000200000101'.
        <fs_product>-product-receiver_product_internal_id = '000000000200000295'."'000000000200000101'.
        <fs_product>-product-base_measure_unit_code       = 'EA'.
        <fs_product>-product-classification = lt_classification.

        proxy->product_mdmbulk_replicate_requ(
          EXPORTING
            input = request ).
        COMMIT WORK.

      CATCH cx_ai_system_fault INTO DATA(lx_fault).
        out->write( lx_fault->get_text( ) ).
    ENDTRY.


  ENDMETHOD.


  METHOD create_system_uuid.
    DATA(lo_uuid) = cl_uuid_factory=>create_system_uuid( ).
    TRY.
        uuid = lo_uuid->create_uuid_x16( ).
      CATCH cx_uuid_error INTO DATA(lx_uuid_error).
    ENDTRY.
  ENDMETHOD.


  METHOD create_product_classifi_neww.

    SELECT * FROM zmat_classification WITH PRIVILEGED ACCESS
      WHERE taskidno = @taxkid
      INTO TABLE @DATA(lt_class).
    IF lt_class IS INITIAL.
      RETURN.
    ENDIF.

    SELECT  FROM zmat_charval WITH PRIVILEGED ACCESS AS A
    FIELDS A~charname , A~charvalue , A~taskidno , A~class
      WHERE taskidno = @taxkid
      INTO TABLE @DATA(lt_charval).

    SELECT SINGLE baseunit FROM i_product WITH PRIVILEGED ACCESS
      WHERE product = @iv_product
      INTO @DATA(lv_baseunit).

    DATA(lv_product) = |{ iv_product ALPHA = IN WIDTH = 18 }|.

    DATA(lt_classification) = VALUE zmatcclassification_tab(
      FOR c IN lt_class
      ( class_assignment = VALUE #(
          ( class_type                     = c-classtype
            class_assignment_list_complete = abap_true
            class_assignment = VALUE #(
              ( action_code = '04'"c-clactioncode
                class       = c-class
                clfn_status = c-clstatus
                std_class   = c-clstdclass ) ) ) )
        characteristic_valuation = VALUE #(
          ( class_type                    = c-classtype
            characteristic_valuation_list = abap_true
            characteristic_valuation = VALUE #(
              FOR v IN lt_charval WHERE ( class = c-class AND charvalue IS NOT INITIAL )
              ( action_code               = '04'"c-clactioncode
                characteristic            = v-charname
                charc_value               = v-charvalue
                charc_value_interval_type = '1' ) ) ) ) ) ).

    TRY.
        DATA(destination) = cl_soap_destination_provider=>create_by_comm_arrangement(
                              comm_scenario  = 'ZCS_PRODUCTCL'
                              service_id     = 'ZPRODUCTREP_SPRX'
                              comm_system_id = 'ZMATCL' ).

        DATA(proxy)   = NEW zmatcco_product_mdmbulk_replic( destination = destination ).
        DATA(request) = VALUE zmatcproduct_mdmbulk_replicat1( ).

        request-product_mdmbulk_replicate_requ-message_header-id-content = create_system_uuid( ).
        request-product_mdmbulk_replicate_requ-message_header-sender_business_system_id = '12345'.

        APPEND VALUE #(
            message_header = VALUE #( id-content                = create_system_uuid( )
                                      sender_business_system_id = '12345' )
            product        = VALUE #( anpcode                        = '04'
                                      reconciliation_period_counter  = '1'
                                      change_ordinal_number_value    = '1'
                                      product_internal_id            = lv_product
                                      receiver_product_internal_id   = lv_product
                                      base_measure_unit_code         = lv_baseunit  "ISO code needed for some UoMs
                                      classification                 = lt_classification ) )
          TO request-product_mdmbulk_replicate_requ-product_mdmreplicate_request_m.

        proxy->product_mdmbulk_replicate_requ( input = request ).
        COMMIT WORK.

        statusretun = |S Classification sent for material { iv_product }|.

      CATCH cx_soap_destination_error cx_ai_system_fault INTO DATA(lx).
        statusretun = |E Classification failed: { lx->get_text( ) }|.
    ENDTRY.

  ENDMETHOD.


  METHOD create_product_classifi.
""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
  ENDMETHOD.


   METHOD create_product_classifi_new.

*    SELECT * FROM zmat_classification WITH PRIVILEGED ACCESS
*      WHERE taskidno = @taxkid
*      INTO TABLE @DATA(lt_class).
*    IF lt_class IS INITIAL.
*      statusretun = |E No classification data for task { taxkid }|.
*      RETURN.
*    ENDIF.
*
*    SELECT * FROM zmat_charval WITH PRIVILEGED ACCESS
*      WHERE taskidno = @taxkid
*      INTO TABLE @DATA(lt_charval).
*
*    " FIX 1: pad the material BEFORE the select
    DATA(lv_product) = |{ iv_product ALPHA = IN WIDTH = 18 }|.
*
*    SELECT SINGLE baseunit FROM i_product WITH PRIVILEGED ACCESS
*      WHERE product = @lv_product
*      INTO @DATA(lv_baseunit).
*    IF sy-subrc <> 0.
*      statusretun = |E Material { iv_product } not found in I_PRODUCT|.
*      RETURN.
*    ENDIF.
*
*    " FIX 2: convert internal UoM to ISO code (verify field name in your release)
*    SELECT SINGLE unitofmeasureisocode FROM i_unitofmeasure WITH PRIVILEGED ACCESS
*      WHERE unitofmeasure = @lv_baseunit
*      INTO @DATA(lv_iso_unit).
*    IF lv_iso_unit IS INITIAL.
*      lv_iso_unit = lv_baseunit.
*    ENDIF.
*
*    " FIX 3: action_code hardcoded to '04', std_class removed
*    DATA(lt_classification) = VALUE zmatcclassification_tab(
*      FOR c IN lt_class
*      ( class_assignment = VALUE #(
*          ( class_type                     = c-classtype
*            class_assignment_list_complete = abap_true
*            class_assignment = VALUE #(
*              ( action_code = '04'
*                class       = c-class
*                clfn_status = c-clstatus ) ) ) )
*        characteristic_valuation = VALUE #(
*          ( class_type                    = c-classtype
*            characteristic_valuation_list = abap_true
*            characteristic_valuation = VALUE #(
*              FOR v IN lt_charval WHERE ( class = c-class AND charvalue IS NOT INITIAL )
*              ( action_code               = '04'
*                characteristic            = v-charname
*                charc_value               = v-charvalue
*                charc_value_interval_type = '1' ) ) ) ) ) ).

DATA : messageid type string,
       messageheaderid type string.
messageid = create_system_uuid( ).
messageheaderid = create_system_uuid( )..

    TRY.
        DATA(destination) = cl_soap_destination_provider=>create_by_comm_arrangement(
                              comm_scenario  = 'ZCS_PRODUCTCL'
                              service_id     = 'ZPRODUCTREP_SPRX'
                              comm_system_id = 'ZMATCL' ).

        DATA(proxy)   = NEW zmatcco_product_mdmbulk_replic( destination = destination ).
*        DATA(request) = VALUE zmatcproduct_mdmbulk_replicat1( ).
*        request-product_mdmbulk_replicate_requ-message_header-id-content = messageid.
*        request-product_mdmbulk_replicate_requ-message_header-sender_business_system_id = '12345'.
*        APPEND VALUE #(
*            message_header = VALUE #( id-content                = messageheaderid
*                                      sender_business_system_id = '12345' )
*            product        = VALUE #( reconciliation_period_counter = '1'
*                                      change_ordinal_number_value   = '1'
*                                      product_internal_id           = lv_product
*                                      receiver_product_internal_id  = lv_product
*                                      base_measure_unit_code        = lv_iso_unit
*                                      classification                = lt_classification ) )
*          TO request-product_mdmbulk_replicate_requ-product_mdmreplicate_request_m.
DATA(request) = VALUE zmatcproduct_mdmbulk_replicat1( ).
        request-product_mdmbulk_replicate_requ-message_header-id-content = messageid.
        request-product_mdmbulk_replicate_requ-message_header-sender_business_system_id = '12345'.
        DATA(lt_class_items) = VALUE zmatcclass_assignment_tab(
          ( action_code = '04'
            class       = 'COALQUALITY'
            clfn_status = '1' )
      ).
        DATA(lt_charc_vals) = VALUE zmatccharacteristic_valuat_tab(
            ( action_code         = '04'
              characteristic         = 'VM'
              charc_value            = '3'
              charc_value_interval_type = '1' )
            ( action_code            = '04'
              characteristic         = 'ASH'
              charc_value            = '3'
              charc_value_interval_type = '1' )
        ).

        DATA(lt_classification) = VALUE zmatcclassification_tab(
            (
              class_assignment = VALUE #(
                  (
                    class_type                          = '001'
                    class_assignment_list_complete      = abap_true
                    class_assignment                    = lt_class_items
                  )
              )
              characteristic_valuation = VALUE #(
                  (
                    class_type                                    = '001'
                    characteristic_valuation_list = abap_true
                    characteristic_valuation                      = lt_charc_vals
                  )
              )
            )
        ).


        APPEND INITIAL LINE TO request-product_mdmbulk_replicate_requ-product_mdmreplicate_request_m ASSIGNING FIELD-SYMBOL(<fs_product>).

        <fs_product>-message_header-id-content          = messageheaderid.
        <fs_product>-message_header-sender_business_system_id = '12345'.

        <fs_product>-product-reconciliation_period_counter = '1'.

        <fs_product>-product-change_ordinal_number_value = '1'.

        <fs_product>-product-product_internal_id         = lv_product."'000000000200000101'.
        <fs_product>-product-receiver_product_internal_id = lv_product."'000000000200000101'.
        <fs_product>-product-base_measure_unit_code       = 'EA'.
        <fs_product>-product-classification = lt_classification.

        proxy->product_mdmbulk_replicate_requ( input = request ).
        COMMIT WORK.

        statusretun = |S Classification sent for material { iv_product }|.

      CATCH cx_soap_destination_error cx_ai_system_fault INTO DATA(lx).
        statusretun = |E Classification failed: { lx->get_text( ) }|.
    ENDTRY.


""""""""""""""Material Confirmation of classification """""""""""""""""""
  TRY.
        DATA(destination_conf) = cl_soap_destination_provider=>create_by_comm_arrangement(
                                  comm_scenario  = 'ZCS_PRODUCTCL'
                                 service_id     = 'ZPRODUCTCONF_SPRX'
                                  comm_system_id = 'ZMATCL' ).
      CATCH cx_soap_destination_error INTO DATA(lv_catchexception).
    ENDTRY.
    TRY.
        DATA(proxy1) = NEW zpro_confco_product_mdmbulk_re( destination =  destination_conf ).
        DATA(productrequestconf) = VALUE zpro_confproduct_mdmbulk_repl1( ).
        productrequestconf-product_mdmbulk_replicate_conf-message_header = VALUE #( id-content = create_system_uuid( )
                                                                                    uuid-content =  create_system_uuid( )
                                                                                    reference_id-content = messageid
                                                                                    sender_business_system_id = '0M5HI8T'
                                                                                    recipient_business_system_id = '12345' ) .
        productrequestconf-product_mdmbulk_replicate_conf-product_mdmreplicate_confirmat = VALUE #( ( message_header-id-content = create_system_uuid( )
        message_header-uuid-content = create_system_uuid( )
        message_header-reference_id-content = messageheaderid
        message_header-sender_business_system_id = '0M5HI8T'
        message_header-recipient_business_system_id = '12345'
        product-product_internal_id = lv_product
        product-unformatted_product_internal_i = lv_product
        product-unformatted_receiver_product_i = lv_product
        product-receiver_product_internal_id =   lv_product ) ) .
        proxy1->product_mdmbulk_replicate_conf(
          EXPORTING
            input = productrequestconf
        ).
        COMMIT WORK.
      CATCH cx_ai_system_fault INTO DATA(lv).
    ENDTRY.

  ENDMETHOD.
ENDCLASS.
