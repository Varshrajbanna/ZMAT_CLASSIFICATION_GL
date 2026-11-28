class ZPRO_CONFCO_PRODUCT_MDMBULK_RE definition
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
  methods PRODUCT_MDMBULK_REPLICATE_CONF
    importing
      !INPUT type ZPRO_CONFPRODUCT_MDMBULK_REPL1
    raising
      CX_AI_SYSTEM_FAULT .
protected section.
private section.
ENDCLASS.



CLASS ZPRO_CONFCO_PRODUCT_MDMBULK_RE IMPLEMENTATION.


  method CONSTRUCTOR.

  super->constructor(
    class_name          = 'ZPRO_CONFCO_PRODUCT_MDMBULK_RE'
    logical_port_name   = logical_port_name
    destination         = destination
  ).

  endmethod.


  method PRODUCT_MDMBULK_REPLICATE_CONF.

  data(lt_parmbind) = value abap_parmbind_tab(
    ( name = 'INPUT' kind = '0' value = ref #( INPUT ) )
  ).
  if_proxy_client~execute(
    exporting
      method_name = 'PRODUCT_MDMBULK_REPLICATE_CONF'
    changing
      parmbind_tab = lt_parmbind
  ).

  endmethod.
ENDCLASS.
