CLASS z2ui5_cl_jsch_editor DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES z2ui5_if_app.
    DATA mv_status TYPE string.
    DATA mv_type TYPE string.
    DATA mv_schema TYPE string.
    DATA mv_json TYPE string.
    DATA mt_errors TYPE zabaputil_cl_util_jsch_result=>ty_t_error.
    DATA mv_upload TYPE string.
    DATA mv_filename TYPE string.

  PROTECTED SECTION.
    DATA client TYPE REF TO z2ui5_if_client.

    METHODS example.
    METHODS refresh.
    METHODS view_display.
    METHODS download IMPORTING content TYPE xstring mime TYPE string filename TYPE string.

ENDCLASS.

CLASS z2ui5_cl_jsch_editor IMPLEMENTATION.
  METHOD z2ui5_if_app~main.
    me->client = client.
    DATA(event) = client->get_event( ).
    TRY.
        IF client->check_on_init( ) OR event = `EXAMPLE`.
          example( ).
        ENDIF.
        IF event = `UPLOAD`.
          IF strlen( mv_upload ) > 14000000.
            RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error EXPORTING val = `Choose a file smaller than 10 MB.`.
          ENDIF.
          mv_schema = z2ui5_cl_utk_util_context=>conv_get_string_by_xstring( z2ui5_cl_utk_util_context=>conv_get_xstring_by_data_uri( mv_upload ) ).
        ENDIF.
        IF event = `INSTANCE`.
          IF strlen( mv_upload ) > 14000000.
            RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error EXPORTING val = `Choose a file smaller than 10 MB.`.
          ENDIF.
          mv_json = z2ui5_cl_utk_util_context=>conv_get_string_by_xstring( z2ui5_cl_utk_util_context=>conv_get_xstring_by_data_uri( mv_upload ) ).
        ENDIF.
        IF event = `VALID`.
          mv_json = `{"order":"4500004711","quantity":5}`.
        ENDIF.
        mv_type = `Success`.
        " Downloads always use the current input, even without a prior preview.
        refresh( ).
        IF mv_type <> `Error`.
          IF event = `SCHEMA`.
            download( content = z2ui5_cl_utk_util_context=>conv_get_xstring_by_string( mv_schema )
                      mime = `application/schema+json` filename = `schema.json` ).
          ENDIF.
          IF event = `JSON`.
            download( content = z2ui5_cl_utk_util_context=>conv_get_xstring_by_string( mv_json )
                      mime = `application/json` filename = `instance.json` ).
          ENDIF.
        ENDIF.
      CATCH cx_root INTO DATA(error).
        mv_type = `Error`.
        mv_status = error->get_text( ).
        CLEAR mt_errors.
    ENDTRY.
    CLEAR: mv_upload, mv_filename.
    view_display( ).
  ENDMETHOD.

  METHOD example.
    mv_schema = `{` && |\n| && `  "$schema": "https://json-schema.org/draft/2020-12/schema",` && |\n|
             && `  "type": "object",` && |\n| && `  "required": ["order", "quantity"],` && |\n|
             && `  "properties": {` && |\n| && `    "order": {"type": "string", "minLength": 1},` && |\n|
             && `    "quantity": {"type": "integer", "minimum": 1}` && |\n| && `  }` && |\n| && `}`.
    mv_json = `{"order":"4500004711","quantity":0}`.
  ENDMETHOD.

  METHOD refresh.
    CLEAR mt_errors.
    DATA(schema) = zabaputil_cl_util_jsch=>create( mv_schema ).
    DATA(outcome) = schema->validate( mv_json ).
    mt_errors = outcome->errors( ).
    IF outcome->is_valid( ) = abap_true.
      mv_status = `The instance matches the schema.`.
    ELSE.
      mv_type = `Warning`.
      mv_status = |{ lines( mt_errors ) } validation findings. See the instance and schema paths below.|.
    ENDIF.
  ENDMETHOD.

  METHOD download.
    DATA(uri) = |data:{ mime };base64,{ z2ui5_cl_utk_util_context=>conv_encode_x_base64( content ) }|.
    client->follow_up_action( val = z2ui5_if_client=>cs_event-download_b64_file
                              t_arg = VALUE string_table( ( uri ) ( filename ) ) ).
  ENDMETHOD.

  METHOD view_display.
    DATA view TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA page TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA node TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA bar TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA body TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA grid TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA left TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA right TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA list TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA cell TYPE REF TO z2ui5_cl_ui5_view_builder.

    view = z2ui5_cl_ui5_view_builder=>factory( )->ele( n = `View` ns = `mvc`
        )->a( n = `xmlns` v = `sap.m`
        )->a( n = `xmlns:mvc` v = `sap.ui.core.mvc`
        )->a( n = `xmlns:l` v = `sap.ui.layout`
        )->a( n = `xmlns:z2ui5` v = `z2ui5.cc`
        )->a( n = `displayBlock` v = `true`
        )->a( n = `height` v = `100%` ).
    page = view->ele( `Page`
        )->a( n = `title` v = `JSON Schema Editor`
        )->a( n = `showNavButton` b = client->check_app_prev_stack( )
        )->a( n = `navButtonPress` v = client->_event_nav_app_leave( ) ).
    node = page->ele( `subHeader` ).
    bar = node->ele( `OverflowToolbar` ).
    bar->tag( `Button`
        )->a( n = `text` v = `Example`
        )->a( n = `press` v = client->_event( `EXAMPLE` )
        )->a( n = `icon` v = `sap-icon://education` ).
    bar->tag( `Button`
        )->a( n = `text` v = `Save schema`
        )->a( n = `press` v = client->_event( `SCHEMA` )
        )->a( n = `icon` v = `sap-icon://download` ).
    bar->tag( `Button`
        )->a( n = `text` v = `Save instance`
        )->a( n = `press` v = client->_event( `JSON` )
        )->a( n = `icon` v = `sap-icon://download` ).
    bar->tag( `ToolbarSpacer` ).
    bar->tag( `Button`
        )->a( n = `text` v = `Validate`
        )->a( n = `press` v = client->_event( `RUN` )
        )->a( n = `icon` v = `sap-icon://refresh`
        )->a( n = `type` v = `Emphasized` ).
    body = page->ele( `VBox`
        )->a( n = `class` v = `sapUiResponsiveContentPadding` ).
    body->tag( `MessageStrip`
        )->a( n = `text` v = client->_bind( mv_status )
        )->a( n = `type` v = client->_bind( mv_type )
        )->a( n = `showIcon` v = `true`
        )->a( n = `class` v = `sapUiSmallMarginBottom` ).
    grid = body->ele( n = `Grid` ns = `l`
        )->a( n = `defaultSpan` v = `XL6 L6 M12 S12`
        )->a( n = `hSpacing` v = `1`
        )->a( n = `vSpacing` v = `1`
        )->a( n = `containerQuery` v = `true` ).
    left = grid->ele( `Panel`
        )->a( n = `headerText` v = `Schema / Draft 2020-12` ).
    right = grid->ele( `Panel`
        )->a( n = `headerText` v = `JSON instance` ).
    left->tag( n = `FileUploader` ns = `z2ui5`
        )->a( n = `value` v = client->_bind( mv_upload )
        )->a( n = `path` v = client->_bind( mv_filename )
        )->a( n = `buttonText` v = `Load schema`
        )->a( n = `buttonOnly` v = `true`
        )->a( n = `fileType` v = `json`
        )->a( n = `checkDirectUpload` v = `true`
        )->a( n = `upload` v = client->_event( `UPLOAD` ) ).
    left->tag( `Label`
        )->a( n = `text` v = `Schema definition`
        )->a( n = `width` v = `100%`
        )->a( n = `class` v = `sapUiSmallMarginTop` ).
    left->tag( `TextArea`
        )->a( n = `value` v = client->_bind( mv_schema )
        )->a( n = `width` v = `100%`
        )->a( n = `rows` v = `16` ).
    right->tag( n = `FileUploader` ns = `z2ui5`
        )->a( n = `value` v = client->_bind( mv_upload )
        )->a( n = `path` v = client->_bind( mv_filename )
        )->a( n = `buttonText` v = `Load instance`
        )->a( n = `buttonOnly` v = `true`
        )->a( n = `fileType` v = `json`
        )->a( n = `checkDirectUpload` v = `true`
        )->a( n = `upload` v = client->_event( `INSTANCE` ) ).
    right->tag( `Label`
        )->a( n = `text` v = `Document to validate`
        )->a( n = `width` v = `100%`
        )->a( n = `class` v = `sapUiSmallMarginTop` ).
    right->tag( `TextArea`
        )->a( n = `value` v = client->_bind( mv_json )
        )->a( n = `width` v = `100%`
        )->a( n = `rows` v = `12` ).
    right->tag( `Button`
        )->a( n = `text` v = `Use valid example instance`
        )->a( n = `press` v = client->_event( `VALID` ) ).
    body->tag( `Title`
        )->a( n = `text` v = `Validation findings`
        )->a( n = `level` v = `H3`
        )->a( n = `class` v = `sapUiSmallMarginTop` ).
    list = body->ele( `Table`
        )->a( n = `items` v = client->_bind( mt_errors )
        )->a( n = `noDataText` v = `No findings`
        )->a( n = `growing` v = `true`
        )->a( n = `growingThreshold` v = `30` ).
    node = list->ele( `columns` ).
    cell = node->ele( `Column` ).
    cell->tag( `Text`
        )->a( n = `text` v = `Message` ).
    cell = node->ele( `Column`
        )->a( n = `minScreenWidth` v = `Tablet`
        )->a( n = `demandPopin` v = `true` ).
    cell->tag( `Text`
        )->a( n = `text` v = `Instance` ).
    cell = node->ele( `Column`
        )->a( n = `minScreenWidth` v = `Tablet`
        )->a( n = `demandPopin` v = `true` ).
    cell->tag( `Text`
        )->a( n = `text` v = `Keyword` ).
    cell = node->ele( `Column`
        )->a( n = `minScreenWidth` v = `Tablet`
        )->a( n = `demandPopin` v = `true` ).
    cell->tag( `Text`
        )->a( n = `text` v = `Schema path` ).
    node = list->ele( `items` ).
    cell = node->ele( `ColumnListItem` ).
    node = cell->ele( `cells` ).
    node->tag( `Text`
        )->a( n = `text` v = `{MESSAGE}` ).
    node->tag( `Text`
        )->a( n = `text` v = `{INSTANCE_LOCATION}` ).
    node->tag( `Text`
        )->a( n = `text` v = `{KEYWORD}` ).
    node->tag( `Text`
        )->a( n = `text` v = `{KEYWORD_LOCATION}` ).

    client->view_display( view->stringify( ) ).
  ENDMETHOD.
ENDCLASS.
