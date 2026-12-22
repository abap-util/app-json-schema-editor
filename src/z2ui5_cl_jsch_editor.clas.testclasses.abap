CLASS ltcl_app DEFINITION DEFERRED.
CLASS z2ui5_cl_jsch_editor DEFINITION LOCAL FRIENDS ltcl_app.

CLASS ltcl_app DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS example FOR TESTING.
    METHODS invalid_json FOR TESTING.
ENDCLASS.

CLASS ltcl_app IMPLEMENTATION.
  METHOD example.
    DATA(app) = NEW z2ui5_cl_jsch_editor( ).
    app->example( ).
    app->mv_type = `Success`.
    app->refresh( ).
    cl_abap_unit_assert=>assert_not_initial( app->mv_status ).
    cl_abap_unit_assert=>assert_not_initial( app->mt_errors ).
    app->mv_json = `{"order":"X","quantity":2}`.
    app->refresh( ).
    cl_abap_unit_assert=>assert_initial( app->mt_errors ).
  ENDMETHOD.
  METHOD invalid_json.
    DATA(app) = NEW z2ui5_cl_jsch_editor( ).
    app->example( ).
    app->mv_json = `[`.
    TRY.
        app->refresh( ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabaputil_cx_util_jsch_error.
        RETURN.
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
