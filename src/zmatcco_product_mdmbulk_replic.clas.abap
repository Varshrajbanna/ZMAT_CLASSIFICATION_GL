class ZMATCCO_PRODUCT_MDMBULK_REPLIC definition
  public
  inheriting from CL_PROXY_CLIENT
  create public .

public section.

  methods CONSTRUCTOR
    importing
      !DESTINATION type ref to IF_PROXY_DESTINATION optional
      !LOGICAL_PORT_NAME type PRX_LOGICAL_PORT_NAME optional
    preferred parameter LOGICAL_PORT_NAME
    raising
      CX_AI_SYSTEM_FAULT .
  methods PRODUCT_MDMBULK_REPLICATE_REQU
    importing
      !INPUT type ZMATCPRODUCT_MDMBULK_REPLICAT1
    raising
      CX_AI_SYSTEM_FAULT .
protected section.
private section.
ENDCLASS.



CLASS ZMATCCO_PRODUCT_MDMBULK_REPLIC IMPLEMENTATION.


  method CONSTRUCTOR.

  super->constructor(
    class_name          = 'ZMATCCO_PRODUCT_MDMBULK_REPLIC'
    logical_port_name   = logical_port_name
    destination         = destination
  ).

  endmethod.


  method PRODUCT_MDMBULK_REPLICATE_REQU.

  data(lt_parmbind) = value abap_parmbind_tab(
    ( name = 'INPUT' kind = '0' value = ref #( INPUT ) )
  ).
  if_proxy_client~execute(
    exporting
      method_name = 'PRODUCT_MDMBULK_REPLICATE_REQU'
    changing
      parmbind_tab = lt_parmbind
  ).

  endmethod.
ENDCLASS.
