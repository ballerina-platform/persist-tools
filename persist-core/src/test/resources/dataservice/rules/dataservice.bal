// AUTO-GENERATED FILE. DO NOT MODIFY.

// This file is an auto-generated file by Ballerina persistence layer for model.
// It should not be modified by hand.

import ballerina/dataservice;
import ballerina/dataservice.http as dsHttp;
import ballerina/http;
import ballerina/openapi;
import ballerina/persist;

# The listener of the data service.
listener http:Listener dataserviceListener =
        new (dataserviceConfig.port, dataserviceConfig.listenerConfig);

@openapi:ServiceInfo {embed: true, title: "hr"}
@http:ServiceConfig {cors: dataserviceConfig.serviceConfig.cors}
service http:InterceptableService /api on dataserviceListener {

    private final Client persistClient;
    private final dataservice:PageConfig pageConfig;

    # Creates the persist client, and checks the page sizes.
    #
    # + return - An error when the client cannot be created or a setting is invalid
    function init() returns error? {
        self.persistClient = check new ();
        self.pageConfig = check dataservice:toPageConfig(dataserviceConfig.pageSize, dataserviceConfig.maxPageSize);
    }

    # Answers the errors that `ballerina/http` raises with the `DataserviceError` body.
    #
    # + return - The error interceptor
    public function createInterceptors() returns DataserviceErrorInterceptor => new;

    # Gets a page of orders.
    #
    # + filter - The conditions that the orders match
    # + sort - The fields to sort by, each descending when it starts with `-`
    # + size - The number of orders in the page
    # + offset - The number of orders to skip
    # + fields - The fields to return; the key fields are always returned
    # + return - A page of orders, or the error response
    resource function get orders(OrderFilter? filter = (),
            string[]? sort = (), int? size = (), int? offset = (), string[]? fields = ())
            returns OrderList|OrderPartialList|dsHttp:InvalidInput|dsHttp:InternalError {
        dataservice:Query|dataservice:DataserviceError|dataservice:ConversionError query =
            dataservice:toQuery(dataserviceOrderEntity, self.pageConfig, filter, sort, size, offset);
        if query !is dataservice:Query {
            return dsHttp:toQueryError(query, "Order");
        }
        dataservice:DataserviceError? invalidFields =
            dataservice:checkFields(dataserviceOrderEntity, fields);
        if invalidFields is dataservice:DataserviceError {
            return dsHttp:toQueryError(invalidFields, "Order");
        }
        if fields is string[] {
            stream<OrderWithRelations, persist:Error?> rows = self.persistClient->/orders(
                dataservice:toTargetType(dataserviceOrderEntity, fields, OrderWithRelations),
                whereClause = query.whereClause, orderByClause = query.orderByClause,
                limitClause = query.limitClause, offsetClause = query.offsetClause
            );
            map<anydata>[]|persist:Error partials = from OrderWithRelations item in rows
                select dataservice:toPartial(item, dataserviceOrderEntity, fields);
            if partials is persist:Error {
                return dsHttp:toListError(partials, "Order");
            }
            boolean hasMore = dataservice:trimToPage(partials, query);
            OrderPartial[]|error converted = partials.cloneWithType();
            if converted is error {
                return dsHttp:toListError(converted, "Order");
            }
            return <OrderPartialList>{items: converted, hasMore};
        }
        stream<Order, persist:Error?> rows = self.persistClient->/orders(Order,
            whereClause = query.whereClause, orderByClause = query.orderByClause,
            limitClause = query.limitClause, offsetClause = query.offsetClause
        );
        OrderPayload[]|persist:Error items = from Order item in rows
            select transformOrderToPayload(item);
        if items is persist:Error {
            return dsHttp:toListError(items, "Order");
        }
        boolean hasMore = dataservice:trimToPage(items, query);
        return <OrderList>{items, hasMore};
    }

    # Gets an order by its key.
    #
    # + id - The id of the order
    # + fields - The fields to return; the key fields are always returned
    # + return - The order, or the error response
    resource function get orders/[int id](string[]? fields = ())
            returns OrderPayload|OrderPartial|dsHttp:NotFound|dsHttp:InvalidInput|dsHttp:InternalError {
        dataservice:DataserviceError? invalidFields =
            dataservice:checkFields(dataserviceOrderEntity, fields);
        if invalidFields is dataservice:DataserviceError {
            return dsHttp:toQueryError(invalidFields, "Order");
        }
        if fields is string[] {
            OrderWithRelations|persist:Error item = self.persistClient->/orders/[id](
                dataservice:toTargetType(dataserviceOrderEntity, fields, OrderWithRelations)
            );
            if item is persist:Error {
                return dsHttp:toGetError(item, "Order", [id]);
            }
            map<anydata> partial = dataservice:toPartial(item, dataserviceOrderEntity, fields);
            OrderPartial|error converted = partial.cloneWithType();
            if converted is error {
                return dsHttp:toGetError(converted, "Order", [id]);
            }
            return converted;
        }
        Order|persist:Error item = self.persistClient->/orders/[id];
        if item is persist:Error {
            return dsHttp:toGetError(item, "Order", [id]);
        }
        return transformOrderToPayload(item);
    }

    # Gets the customer of an order.
    #
    # + id - The id of the order
    # + fields - The fields of the customer to return; the key fields are always returned
    # + return - The customer, or the error response
    resource function get orders/[int id]/customer(string[]? fields = ())
            returns Customer|CustomerRelatedPartial|dsHttp:NotFound|dsHttp:InvalidInput|dsHttp:InternalError {
        dataservice:DataserviceError? invalidFields =
            dataservice:checkFields(dataserviceCustomerEntity, fields, false);
        if invalidFields is dataservice:DataserviceError {
            return dsHttp:toQueryError(invalidFields, "Customer");
        }
        Order|persist:Error item = self.persistClient->/orders/[id];
        if item is persist:Error {
            return dsHttp:toGetError(item, "Order", [id], "get related");
        }
        Customer|persist:Error related = self.persistClient->/customers/[item.customerId];
        if related is persist:NotFoundError {
            return <dsHttp:NotFound>{body: dataservice:toRelatedNotFoundError(dataserviceOrderEntity, "customer", [id])};
        }
        if related is persist:Error {
            return dsHttp:toListError(related, "Order", "get related");
        }
        if fields is string[] {
            CustomerRelatedPartial|error partial =
                dataservice:selectFields(related, dataserviceCustomerEntity, fields).cloneWithType();
            if partial is error {
                return dsHttp:toListError(partial, "Order", "get related");
            }
            return partial;
        }
        return related;
    }

    # Creates one or more orders.
    #
    # + payload - The order, or the orders, to create
    # + return - The created order or orders, or the error response
    resource function post orders(OrderInsertPayload|OrderInsertPayload[] payload)
            returns OrderCreated|OrderListCreated|dsHttp:InvalidInput|dsHttp:Conflict|dsHttp:ConstraintViolation|dsHttp:InternalError {
        OrderInsertPayload[] entries = payload is OrderInsertPayload[] ? payload : [payload];
        dataservice:DataserviceError? tooMany = dataservice:checkCreateSize(entries.length(), self.pageConfig);
        if tooMany is dataservice:DataserviceError {
            return <dsHttp:InvalidInput>{body: tooMany};
        }
        OrderInsert[] values = [];
        foreach OrderInsertPayload entry in entries {
            OrderInsert|dsHttp:InvalidInput value = transformPayloadToOrderInsert(entry);
            if value is dsHttp:InvalidInput {
                return value;
            }
            values.push(value);
        }
        OrderPayload[] items = [];
        if values.length() > 0 {
            do {
                transaction {
                    int[] keys = check self.persistClient->/orders.post(values);
                    dataservice:KeyValue[][] keyValues = from int key in keys
                        select [key];
                    dataservice:Query query = dataservice:toKeysQuery(dataserviceOrderEntity, keyValues);
                    stream<Order, persist:Error?> stored = self.persistClient->/orders(Order,
                        whereClause = query.whereClause, orderByClause = query.orderByClause
                    );
                    Order[] rows = check from Order item in stored
                        select item;
                    check dataservice:orderByKeys(rows, dataserviceOrderEntity, keyValues);
                    items = from Order item in rows
                        select transformOrderToPayload(item);
                    check commit;
                }
            } on fail error err {
                return dsHttp:toCreateError(err, "Order");
            }
        }
        if payload is OrderInsertPayload[] {
            return <OrderListCreated>{body: {items, hasMore: false}};
        }
        OrderPayload created = items[0];
        return <OrderCreated>{
            headers: {"Location": dsHttp:toLocation("/api/orders", [created.id])},
            body: created
        };
    }

    # Updates an order by its key.
    #
    # + id - The id of the order
    # + payload - The fields of the order to update
    # + return - The updated order, or no content when it cannot be read back, or the error response
    resource function patch orders/[int id](OrderUpdatePayload payload)
            returns OrderPayload|http:NoContent|dsHttp:NotFound|dsHttp:InvalidInput|dsHttp:Conflict|dsHttp:ConstraintViolation|dsHttp:InternalError {
        OrderUpdate|dsHttp:InvalidInput value = transformPayloadToOrderUpdate(payload);
        if value is dsHttp:InvalidInput {
            return value;
        }
        Order|persist:Error item;
        if value.length() == 0 {
            item = self.persistClient->/orders/[id];
        } else {
            item = self.persistClient->/orders/[id].put(value);
        }
        if item is persist:Error {
            return dsHttp:toUpdateError(item, "Order", [id]);
        }
        return transformOrderToPayload(item);
    }

    # Deletes an order by its key.
    #
    # + id - The id of the order
    # + return - The deleted order, or the error response
    resource function delete orders/[int id]()
            returns OrderPayload|dsHttp:NotFound|dsHttp:InvalidInput|dsHttp:ConstraintViolation|dsHttp:InternalError {
        Order|persist:Error item = self.persistClient->/orders/[id].delete();
        if item is persist:Error {
            return dsHttp:toDeleteError(item, "Order", [id]);
        }
        return transformOrderToPayload(item);
    }

    # Gets a page of customers.
    #
    # + filter - The conditions that the customers match
    # + sort - The fields to sort by, each descending when it starts with `-`
    # + size - The number of customers in the page
    # + offset - The number of customers to skip
    # + fields - The fields to return; the key fields are always returned
    # + return - A page of customers, or the error response
    resource function get customers(CustomerFilter? filter = (),
            string[]? sort = (), int? size = (), int? offset = (), string[]? fields = ())
            returns CustomerList|CustomerPartialList|dsHttp:InvalidInput|dsHttp:InternalError {
        dataservice:Query|dataservice:DataserviceError|dataservice:ConversionError query =
            dataservice:toQuery(dataserviceCustomerEntity, self.pageConfig, filter, sort, size, offset);
        if query !is dataservice:Query {
            return dsHttp:toQueryError(query, "Customer");
        }
        dataservice:DataserviceError? invalidFields =
            dataservice:checkFields(dataserviceCustomerEntity, fields);
        if invalidFields is dataservice:DataserviceError {
            return dsHttp:toQueryError(invalidFields, "Customer");
        }
        if fields is string[] {
            stream<CustomerWithRelations, persist:Error?> rows = self.persistClient->/customers(
                dataservice:toTargetType(dataserviceCustomerEntity, fields, CustomerWithRelations),
                whereClause = query.whereClause, orderByClause = query.orderByClause,
                limitClause = query.limitClause, offsetClause = query.offsetClause
            );
            map<anydata>[]|persist:Error partials = from CustomerWithRelations item in rows
                select dataservice:toPartial(item, dataserviceCustomerEntity, fields);
            if partials is persist:Error {
                return dsHttp:toListError(partials, "Customer");
            }
            boolean hasMore = dataservice:trimToPage(partials, query);
            CustomerPartial[]|error converted = partials.cloneWithType();
            if converted is error {
                return dsHttp:toListError(converted, "Customer");
            }
            return <CustomerPartialList>{items: converted, hasMore};
        }
        stream<Customer, persist:Error?> rows = self.persistClient->/customers(Customer,
            whereClause = query.whereClause, orderByClause = query.orderByClause,
            limitClause = query.limitClause, offsetClause = query.offsetClause
        );
        Customer[]|persist:Error items = from Customer item in rows
            select item;
        if items is persist:Error {
            return dsHttp:toListError(items, "Customer");
        }
        boolean hasMore = dataservice:trimToPage(items, query);
        return <CustomerList>{items, hasMore};
    }

    # Gets a customer by its key.
    #
    # + id - The id of the customer
    # + fields - The fields to return; the key fields are always returned
    # + return - The customer, or the error response
    resource function get customers/[int id](string[]? fields = ())
            returns Customer|CustomerPartial|dsHttp:NotFound|dsHttp:InvalidInput|dsHttp:InternalError {
        dataservice:DataserviceError? invalidFields =
            dataservice:checkFields(dataserviceCustomerEntity, fields);
        if invalidFields is dataservice:DataserviceError {
            return dsHttp:toQueryError(invalidFields, "Customer");
        }
        if fields is string[] {
            CustomerWithRelations|persist:Error item = self.persistClient->/customers/[id](
                dataservice:toTargetType(dataserviceCustomerEntity, fields, CustomerWithRelations)
            );
            if item is persist:Error {
                return dsHttp:toGetError(item, "Customer", [id]);
            }
            map<anydata> partial = dataservice:toPartial(item, dataserviceCustomerEntity, fields);
            CustomerPartial|error converted = partial.cloneWithType();
            if converted is error {
                return dsHttp:toGetError(converted, "Customer", [id]);
            }
            return converted;
        }
        Customer|persist:Error item = self.persistClient->/customers/[id];
        if item is persist:Error {
            return dsHttp:toGetError(item, "Customer", [id]);
        }
        return item;
    }

    # Gets a page of warehouses.
    #
    # + filter - The conditions that the warehouses match
    # + sort - The fields to sort by, each descending when it starts with `-`
    # + size - The number of warehouses in the page
    # + offset - The number of warehouses to skip
    # + fields - The fields to return; the key fields are always returned
    # + return - A page of warehouses, or the error response
    resource function get warehouses(WarehouseFilter? filter = (),
            string[]? sort = (), int? size = (), int? offset = (), string[]? fields = ())
            returns WarehouseList|WarehousePartialList|dsHttp:InvalidInput|dsHttp:InternalError {
        dataservice:Query|dataservice:DataserviceError|dataservice:ConversionError query =
            dataservice:toQuery(dataserviceWarehouseEntity, self.pageConfig, filter, sort, size, offset);
        if query !is dataservice:Query {
            return dsHttp:toQueryError(query, "Warehouse");
        }
        dataservice:DataserviceError? invalidFields =
            dataservice:checkFields(dataserviceWarehouseEntity, fields);
        if invalidFields is dataservice:DataserviceError {
            return dsHttp:toQueryError(invalidFields, "Warehouse");
        }
        if fields is string[] {
            stream<WarehouseWithRelations, persist:Error?> rows = self.persistClient->/warehouses(
                dataservice:toTargetType(dataserviceWarehouseEntity, fields, WarehouseWithRelations),
                whereClause = query.whereClause, orderByClause = query.orderByClause,
                limitClause = query.limitClause, offsetClause = query.offsetClause
            );
            map<anydata>[]|persist:Error partials = from WarehouseWithRelations item in rows
                select dataservice:toPartial(item, dataserviceWarehouseEntity, fields);
            if partials is persist:Error {
                return dsHttp:toListError(partials, "Warehouse");
            }
            boolean hasMore = dataservice:trimToPage(partials, query);
            do {
                if dataservice:isIncluded(fields, "orders") {
                    foreach int i in 0 ..< partials.length() {
                        dataservice:Query include = dataservice:toIncludeQuery(
                                dataserviceWarehouseEntity, "orders", [partials[i]], self.pageConfig);
                        stream<Order, persist:Error?> includedRows = self.persistClient->/orders(Order,
                            whereClause = include.whereClause, orderByClause = include.orderByClause,
                            limitClause = include.limitClause
                        );
                        OrderPayload[] included = check from Order row in includedRows
                            select transformOrderToPayload(row);
                        boolean includedMore = dataservice:trimToPage(included, include);
                        dataservice:attachMany(
                                partials[i], dataserviceWarehouseEntity, "orders", included, includedMore, fields);
                    }
                }
            } on fail error err {
                return dsHttp:toListError(err, "Warehouse");
            }
            WarehousePartial[]|error converted = partials.cloneWithType();
            if converted is error {
                return dsHttp:toListError(converted, "Warehouse");
            }
            return <WarehousePartialList>{items: converted, hasMore};
        }
        stream<Warehouse, persist:Error?> rows = self.persistClient->/warehouses(Warehouse,
            whereClause = query.whereClause, orderByClause = query.orderByClause,
            limitClause = query.limitClause, offsetClause = query.offsetClause
        );
        Warehouse[]|persist:Error items = from Warehouse item in rows
            select item;
        if items is persist:Error {
            return dsHttp:toListError(items, "Warehouse");
        }
        boolean hasMore = dataservice:trimToPage(items, query);
        return <WarehouseList>{items, hasMore};
    }

    # Gets a warehouse by its key.
    #
    # + id - The id of the warehouse
    # + fields - The fields to return; the key fields are always returned
    # + return - The warehouse, or the error response
    resource function get warehouses/[int id](string[]? fields = ())
            returns Warehouse|WarehousePartial|dsHttp:NotFound|dsHttp:InvalidInput|dsHttp:InternalError {
        dataservice:DataserviceError? invalidFields =
            dataservice:checkFields(dataserviceWarehouseEntity, fields);
        if invalidFields is dataservice:DataserviceError {
            return dsHttp:toQueryError(invalidFields, "Warehouse");
        }
        if fields is string[] {
            WarehouseWithRelations|persist:Error item = self.persistClient->/warehouses/[id](
                dataservice:toTargetType(dataserviceWarehouseEntity, fields, WarehouseWithRelations)
            );
            if item is persist:Error {
                return dsHttp:toGetError(item, "Warehouse", [id]);
            }
            map<anydata> partial = dataservice:toPartial(item, dataserviceWarehouseEntity, fields);
            do {
                if dataservice:isIncluded(fields, "orders") {
                    dataservice:Query include = dataservice:toIncludeQuery(
                            dataserviceWarehouseEntity, "orders", [partial], self.pageConfig);
                    stream<Order, persist:Error?> includedRows = self.persistClient->/orders(Order,
                        whereClause = include.whereClause, orderByClause = include.orderByClause,
                        limitClause = include.limitClause
                    );
                    OrderPayload[] included = check from Order row in includedRows
                        select transformOrderToPayload(row);
                    boolean includedMore = dataservice:trimToPage(included, include);
                    dataservice:attachMany(
                            partial, dataserviceWarehouseEntity, "orders", included, includedMore, fields);
                }
            } on fail error err {
                return dsHttp:toGetError(err, "Warehouse", [id]);
            }
            WarehousePartial|error converted = partial.cloneWithType();
            if converted is error {
                return dsHttp:toGetError(converted, "Warehouse", [id]);
            }
            return converted;
        }
        Warehouse|persist:Error item = self.persistClient->/warehouses/[id];
        if item is persist:Error {
            return dsHttp:toGetError(item, "Warehouse", [id]);
        }
        return item;
    }

    # Gets the orders of a warehouse.
    #
    # + id - The id of the warehouse
    # + filter - The conditions that the orders match
    # + sort - The fields to sort by, each descending when it starts with `-`
    # + size - The number of orders in the page
    # + offset - The number of orders to skip
    # + fields - The fields of the orders to return; the key fields are always returned
    # + return - A page of the orders, or the error response
    resource function get warehouses/[int id]/orders(OrderFilter? filter = (),
            string[]? sort = (), int? size = (), int? offset = (), string[]? fields = ())
            returns OrderList|OrderRelatedPartialList|dsHttp:NotFound|dsHttp:InvalidInput|dsHttp:InternalError {
        dataservice:DataserviceError? invalidFields =
            dataservice:checkFields(dataserviceOrderEntity, fields, false);
        if invalidFields is dataservice:DataserviceError {
            return dsHttp:toQueryError(invalidFields, "Order");
        }
        map<anydata> itemKey = {"id": id};
        dataservice:Query|dataservice:DataserviceError|dataservice:ConversionError query =
            dataservice:toRelatedQuery(
                dataserviceWarehouseEntity, "orders", itemKey, self.pageConfig, filter, sort, size, offset);
        if query !is dataservice:Query {
            return dsHttp:toQueryError(query, "Order");
        }
        stream<Order, persist:Error?> rows = self.persistClient->/orders(Order,
            whereClause = query.whereClause, orderByClause = query.orderByClause,
            limitClause = query.limitClause, offsetClause = query.offsetClause
        );
        OrderPayload[]|persist:Error items = from Order related in rows
            select transformOrderToPayload(related);
        if items is persist:Error {
            return dsHttp:toListError(items, "Warehouse", "get related");
        }
        boolean hasMore = dataservice:trimToPage(items, query);
        if items.length() == 0 {
            Warehouse|persist:Error item = self.persistClient->/warehouses/[id];
            if item is persist:Error {
                return dsHttp:toGetError(item, "Warehouse", [id], "get related");
            }
            return <OrderList>{items, hasMore};
        }
        if fields is string[] {
            OrderRelatedPartial[]|error partials = (from OrderPayload related in items
                select dataservice:selectFields(related, dataserviceOrderEntity, fields)).cloneWithType();
            if partials is error {
                return dsHttp:toListError(partials, "Warehouse", "get related");
            }
            return <OrderRelatedPartialList>{items: partials, hasMore};
        }
        return <OrderList>{items, hasMore};
    }
}

# Answers the errors that `ballerina/http` raises with the `DataserviceError` body.
isolated service class DataserviceErrorInterceptor {
    *http:ResponseErrorInterceptor;

    isolated remote function interceptResponseError(error err, http:RequestContext ctx, http:Response response)
            returns http:NextService? {
        dsHttp:setErrorBody(response, err);
        // The response is changed in place; an error return would add a 500 response to the OpenAPI definition.
        http:NextService|error? next = ctx.next();
        return next is http:NextService ? next : ();
    }
}
