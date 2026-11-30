// AUTO-GENERATED FILE. DO NOT MODIFY.

// This file is an auto-generated file by Ballerina persistence layer for model.
// It should not be modified by hand.

import ballerina/dataservice;

# A list of sales orders.
public type SalesOrderList record {
    # The sales orders
    SalesOrder[] items;
    # Whether records exist after this page
    boolean hasMore;
};

# The conditions that sales orders match, as the `filter` query parameter holds them.
public type SalesOrderFilter record {|
    # The conditions on the `id` field
    record {|
        int eq?;
        int ne?;
        int lt?;
        int lte?;
        int gt?;
        int gte?;
        int[] anyOf?;
    |} id?;
    # The conditions on the `status` field
    record {|
        string eq?;
        string ne?;
        string lt?;
        string lte?;
        string gt?;
        string gte?;
        string[] anyOf?;
        string contains?;
        string startsWith?;
    |} status?;
|};

# A sales order with the fields named in the `fields` query parameter.
public type SalesOrderPartial record {|
    # The `id` field of `SalesOrder`
    int id;
    # The `status` field of `SalesOrder`
    string status?;
    # The related order items, when `fields` names them
    OrderItemRelatedPartialList items?;
|};

# A list of sales orders with the fields named in the `fields` query parameter.
public type SalesOrderPartialList record {
    # The sales orders
    SalesOrderPartial[] items;
    # Whether records exist after this page
    boolean hasMore;
};

# A sales order read through a relation, with the fields named in the `fields` query parameter.
public type SalesOrderRelatedPartial record {|
    # The `id` field of `SalesOrder`
    int id;
    # The `status` field of `SalesOrder`
    string status?;
|};

# The fields of `SalesOrder` that callers can see.
final readonly & dataservice:Field[] dataserviceSalesOrderFields = [
    {name: "id", column: "id", 'type: dataservice:INT, key: true},
    {name: "status", column: "status", 'type: dataservice:STRING}
];

# The description of `SalesOrder` that `ballerina/dataservice` builds queries from.
final dataservice:Entity dataserviceSalesOrderEntity = {
    name: "SalesOrder",
    collection: "salesOrders",
    'resource: "salesorders",
    datastore: dataservice:POSTGRESQL,
    fields: dataserviceSalesOrderFields,
    relations: [
        {
            'field: "items",
            many: true,
            fields: ["id"],
            targetFields: ["salesorderId"],
            target: {
                name: "OrderItem",
                collection: "orderItems",
                'resource: "orderitems",
                datastore: dataservice:POSTGRESQL,
                fields: dataserviceOrderItemFields,
                'table: "order_items",
                schema: "sales"
            }
        }
    ],
    'table: "sales_orders",
    schema: defaultSchema
};

# A list of order items.
public type OrderItemList record {
    # The order items
    OrderItem[] items;
    # Whether records exist after this page
    boolean hasMore;
};

# The conditions that order items match, as the `filter` query parameter holds them.
public type OrderItemFilter record {|
    # The conditions on the `id` field
    record {|
        int eq?;
        int ne?;
        int lt?;
        int lte?;
        int gt?;
        int gte?;
        int[] anyOf?;
    |} id?;
    # The conditions on the `sku` field
    record {|
        string eq?;
        string ne?;
        string lt?;
        string lte?;
        string gt?;
        string gte?;
        string[] anyOf?;
        string contains?;
        string startsWith?;
    |} sku?;
    # The conditions on the `salesorderId` field
    record {|
        int eq?;
        int ne?;
        int lt?;
        int lte?;
        int gt?;
        int gte?;
        int[] anyOf?;
    |} salesorderId?;
|};

# An order item with the fields named in the `fields` query parameter.
public type OrderItemPartial record {|
    # The `id` field of `OrderItem`
    int id;
    # The `sku` field of `OrderItem`
    string sku?;
    # The key of the related 'SalesOrder'.
    int salesorderId?;
    # The related sales order, when `fields` names it
    SalesOrderRelatedPartial? salesOrder?;
|};

# A list of order items with the fields named in the `fields` query parameter.
public type OrderItemPartialList record {
    # The order items
    OrderItemPartial[] items;
    # Whether records exist after this page
    boolean hasMore;
};

# An order item read through a relation, with the fields named in the `fields` query parameter.
public type OrderItemRelatedPartial record {|
    # The `id` field of `OrderItem`
    int id;
    # The `sku` field of `OrderItem`
    string sku?;
    # The key of the related 'SalesOrder'.
    int salesorderId?;
|};

# The order items read through a relation, with the fields named in the `fields` query parameter.
public type OrderItemRelatedPartialList record {
    # The order items, at most `dataserviceConfig.pageSize`
    OrderItemRelatedPartial[] items;
    # Whether more order items exist
    boolean hasMore;
};

# The fields of `OrderItem` that callers can see.
final readonly & dataservice:Field[] dataserviceOrderItemFields = [
    {name: "id", column: "id", 'type: dataservice:INT, key: true},
    {name: "sku", column: "item_sku", 'type: dataservice:STRING},
    {name: "salesorderId", column: "salesorderId", 'type: dataservice:INT}
];

# The description of `OrderItem` that `ballerina/dataservice` builds queries from.
final dataservice:Entity dataserviceOrderItemEntity = {
    name: "OrderItem",
    collection: "orderItems",
    'resource: "orderitems",
    datastore: dataservice:POSTGRESQL,
    fields: dataserviceOrderItemFields,
    relations: [
        {
            'field: "salesOrder",
            many: false,
            fields: ["salesorderId"],
            targetFields: ["id"],
            target: {
                name: "SalesOrder",
                collection: "salesOrders",
                'resource: "salesorders",
                datastore: dataservice:POSTGRESQL,
                fields: dataserviceSalesOrderFields,
                'table: "sales_orders",
                schema: defaultSchema
            }
        }
    ],
    'table: "order_items",
    schema: "sales"
};
