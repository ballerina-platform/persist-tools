import ballerina/dataservice;
import ballerina/persist as _;
import ballerinax/persist.sql;

@dataservice:Expose {operations: [dataservice:READ]}
@sql:Name {value: "sales_orders"}
type SalesOrder record {|
    readonly int id;
    string status;
    OrderItem[] items;
|};

@dataservice:Expose {operations: [dataservice:READ]}
@sql:Name {value: "order_items"}
@sql:Schema {value: "sales"}
type OrderItem record {|
    readonly int id;
    @sql:Name {value: "item_sku"}
    string sku;
    SalesOrder salesOrder;
|};
