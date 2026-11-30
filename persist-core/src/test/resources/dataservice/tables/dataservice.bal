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

@openapi:ServiceInfo {embed: true, title: "shop"}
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

    # Gets a page of sales orders.
    #
    # + filter - The conditions that the sales orders match
    # + sort - The fields to sort by, each descending when it starts with `-`
    # + size - The number of sales orders in the page
    # + offset - The number of sales orders to skip
    # + fields - The fields to return; the key fields are always returned
    # + return - A page of sales orders, or the error response
    resource function get salesOrders(SalesOrderFilter? filter = (),
            string[]? sort = (), int? size = (), int? offset = (), string[]? fields = ())
            returns SalesOrderList|SalesOrderPartialList|dsHttp:InvalidInput|dsHttp:InternalError {
        dataservice:Query|dataservice:DataserviceError|dataservice:ConversionError query =
            dataservice:toQuery(dataserviceSalesOrderEntity, self.pageConfig, filter, sort, size, offset);
        if query !is dataservice:Query {
            return dsHttp:toQueryError(query, "SalesOrder");
        }
        dataservice:DataserviceError? invalidFields =
            dataservice:checkFields(dataserviceSalesOrderEntity, fields);
        if invalidFields is dataservice:DataserviceError {
            return dsHttp:toQueryError(invalidFields, "SalesOrder");
        }
        if fields is string[] {
            stream<SalesOrderWithRelations, persist:Error?> rows = self.persistClient->/salesorders(
                dataservice:toTargetType(dataserviceSalesOrderEntity, fields, SalesOrderWithRelations),
                whereClause = query.whereClause, orderByClause = query.orderByClause,
                limitClause = query.limitClause, offsetClause = query.offsetClause
            );
            map<anydata>[]|persist:Error partials = from SalesOrderWithRelations item in rows
                select dataservice:toPartial(item, dataserviceSalesOrderEntity, fields);
            if partials is persist:Error {
                return dsHttp:toListError(partials, "SalesOrder");
            }
            boolean hasMore = dataservice:trimToPage(partials, query);
            do {
                if dataservice:isIncluded(fields, "items") && partials.length() > 0 {
                    dataservice:Query include = dataservice:toPageIncludeQuery(
                            dataserviceSalesOrderEntity, "items", partials, self.pageConfig);
                    stream<OrderItem, persist:Error?> includedRows = self.persistClient->/orderitems(OrderItem,
                        whereClause = include.whereClause, orderByClause = include.orderByClause
                    );
                    OrderItem[] included = check from OrderItem row in includedRows
                        select row;
                    dataservice:attachManyToPage(
                            partials, dataserviceSalesOrderEntity, "items", included, include, fields);
                }
            } on fail error err {
                return dsHttp:toListError(err, "SalesOrder");
            }
            SalesOrderPartial[]|error converted = partials.cloneWithType();
            if converted is error {
                return dsHttp:toListError(converted, "SalesOrder");
            }
            return <SalesOrderPartialList>{items: converted, hasMore};
        }
        stream<SalesOrder, persist:Error?> rows = self.persistClient->/salesorders(SalesOrder,
            whereClause = query.whereClause, orderByClause = query.orderByClause,
            limitClause = query.limitClause, offsetClause = query.offsetClause
        );
        SalesOrder[]|persist:Error items = from SalesOrder item in rows
            select item;
        if items is persist:Error {
            return dsHttp:toListError(items, "SalesOrder");
        }
        boolean hasMore = dataservice:trimToPage(items, query);
        return <SalesOrderList>{items, hasMore};
    }

    # Gets a sales order by its key.
    #
    # + id - The id of the sales order
    # + fields - The fields to return; the key fields are always returned
    # + return - The sales order, or the error response
    resource function get salesOrders/[int id](string[]? fields = ())
            returns SalesOrder|SalesOrderPartial|dsHttp:NotFound|dsHttp:InvalidInput|dsHttp:InternalError {
        dataservice:DataserviceError? invalidFields =
            dataservice:checkFields(dataserviceSalesOrderEntity, fields);
        if invalidFields is dataservice:DataserviceError {
            return dsHttp:toQueryError(invalidFields, "SalesOrder");
        }
        if fields is string[] {
            SalesOrderWithRelations|persist:Error item = self.persistClient->/salesorders/[id](
                dataservice:toTargetType(dataserviceSalesOrderEntity, fields, SalesOrderWithRelations)
            );
            if item is persist:Error {
                return dsHttp:toGetError(item, "SalesOrder", [id]);
            }
            map<anydata> partial = dataservice:toPartial(item, dataserviceSalesOrderEntity, fields);
            do {
                if dataservice:isIncluded(fields, "items") {
                    dataservice:Query include = dataservice:toIncludeQuery(
                            dataserviceSalesOrderEntity, "items", [partial], self.pageConfig);
                    stream<OrderItem, persist:Error?> includedRows = self.persistClient->/orderitems(OrderItem,
                        whereClause = include.whereClause, orderByClause = include.orderByClause,
                        limitClause = include.limitClause
                    );
                    OrderItem[] included = check from OrderItem row in includedRows
                        select row;
                    boolean includedMore = dataservice:trimToPage(included, include);
                    dataservice:attachMany(
                            partial, dataserviceSalesOrderEntity, "items", included, includedMore, fields);
                }
            } on fail error err {
                return dsHttp:toGetError(err, "SalesOrder", [id]);
            }
            SalesOrderPartial|error converted = partial.cloneWithType();
            if converted is error {
                return dsHttp:toGetError(converted, "SalesOrder", [id]);
            }
            return converted;
        }
        SalesOrder|persist:Error item = self.persistClient->/salesorders/[id];
        if item is persist:Error {
            return dsHttp:toGetError(item, "SalesOrder", [id]);
        }
        return item;
    }

    # Gets the items of a sales order.
    #
    # + id - The id of the sales order
    # + filter - The conditions that the items match
    # + sort - The fields to sort by, each descending when it starts with `-`
    # + size - The number of items in the page
    # + offset - The number of items to skip
    # + fields - The fields of the items to return; the key fields are always returned
    # + return - A page of the items, or the error response
    resource function get salesOrders/[int id]/items(OrderItemFilter? filter = (),
            string[]? sort = (), int? size = (), int? offset = (), string[]? fields = ())
            returns OrderItemList|OrderItemRelatedPartialList|dsHttp:NotFound|dsHttp:InvalidInput|dsHttp:InternalError {
        dataservice:DataserviceError? invalidFields =
            dataservice:checkFields(dataserviceOrderItemEntity, fields, false);
        if invalidFields is dataservice:DataserviceError {
            return dsHttp:toQueryError(invalidFields, "OrderItem");
        }
        map<anydata> itemKey = {"id": id};
        dataservice:Query|dataservice:DataserviceError|dataservice:ConversionError query =
            dataservice:toRelatedQuery(
                dataserviceSalesOrderEntity, "items", itemKey, self.pageConfig, filter, sort, size, offset);
        if query !is dataservice:Query {
            return dsHttp:toQueryError(query, "OrderItem");
        }
        stream<OrderItem, persist:Error?> rows = self.persistClient->/orderitems(OrderItem,
            whereClause = query.whereClause, orderByClause = query.orderByClause,
            limitClause = query.limitClause, offsetClause = query.offsetClause
        );
        OrderItem[]|persist:Error items = from OrderItem related in rows
            select related;
        if items is persist:Error {
            return dsHttp:toListError(items, "SalesOrder", "get related");
        }
        boolean hasMore = dataservice:trimToPage(items, query);
        if items.length() == 0 {
            SalesOrder|persist:Error item = self.persistClient->/salesorders/[id];
            if item is persist:Error {
                return dsHttp:toGetError(item, "SalesOrder", [id], "get related");
            }
            return <OrderItemList>{items, hasMore};
        }
        if fields is string[] {
            OrderItemRelatedPartial[]|error partials = (from OrderItem related in items
                select dataservice:selectFields(related, dataserviceOrderItemEntity, fields)).cloneWithType();
            if partials is error {
                return dsHttp:toListError(partials, "SalesOrder", "get related");
            }
            return <OrderItemRelatedPartialList>{items: partials, hasMore};
        }
        return <OrderItemList>{items, hasMore};
    }

    # Gets a page of order items.
    #
    # + filter - The conditions that the order items match
    # + sort - The fields to sort by, each descending when it starts with `-`
    # + size - The number of order items in the page
    # + offset - The number of order items to skip
    # + fields - The fields to return; the key fields are always returned
    # + return - A page of order items, or the error response
    resource function get orderItems(OrderItemFilter? filter = (),
            string[]? sort = (), int? size = (), int? offset = (), string[]? fields = ())
            returns OrderItemList|OrderItemPartialList|dsHttp:InvalidInput|dsHttp:InternalError {
        dataservice:Query|dataservice:DataserviceError|dataservice:ConversionError query =
            dataservice:toQuery(dataserviceOrderItemEntity, self.pageConfig, filter, sort, size, offset);
        if query !is dataservice:Query {
            return dsHttp:toQueryError(query, "OrderItem");
        }
        dataservice:DataserviceError? invalidFields =
            dataservice:checkFields(dataserviceOrderItemEntity, fields);
        if invalidFields is dataservice:DataserviceError {
            return dsHttp:toQueryError(invalidFields, "OrderItem");
        }
        if fields is string[] {
            stream<OrderItemWithRelations, persist:Error?> rows = self.persistClient->/orderitems(
                dataservice:toTargetType(dataserviceOrderItemEntity, fields, OrderItemWithRelations),
                whereClause = query.whereClause, orderByClause = query.orderByClause,
                limitClause = query.limitClause, offsetClause = query.offsetClause
            );
            map<anydata>[]|persist:Error partials = from OrderItemWithRelations item in rows
                select dataservice:toPartial(item, dataserviceOrderItemEntity, fields);
            if partials is persist:Error {
                return dsHttp:toListError(partials, "OrderItem");
            }
            boolean hasMore = dataservice:trimToPage(partials, query);
            OrderItemPartial[]|error converted = partials.cloneWithType();
            if converted is error {
                return dsHttp:toListError(converted, "OrderItem");
            }
            return <OrderItemPartialList>{items: converted, hasMore};
        }
        stream<OrderItem, persist:Error?> rows = self.persistClient->/orderitems(OrderItem,
            whereClause = query.whereClause, orderByClause = query.orderByClause,
            limitClause = query.limitClause, offsetClause = query.offsetClause
        );
        OrderItem[]|persist:Error items = from OrderItem item in rows
            select item;
        if items is persist:Error {
            return dsHttp:toListError(items, "OrderItem");
        }
        boolean hasMore = dataservice:trimToPage(items, query);
        return <OrderItemList>{items, hasMore};
    }

    # Gets an order item by its key.
    #
    # + id - The id of the order item
    # + fields - The fields to return; the key fields are always returned
    # + return - The order item, or the error response
    resource function get orderItems/[int id](string[]? fields = ())
            returns OrderItem|OrderItemPartial|dsHttp:NotFound|dsHttp:InvalidInput|dsHttp:InternalError {
        dataservice:DataserviceError? invalidFields =
            dataservice:checkFields(dataserviceOrderItemEntity, fields);
        if invalidFields is dataservice:DataserviceError {
            return dsHttp:toQueryError(invalidFields, "OrderItem");
        }
        if fields is string[] {
            OrderItemWithRelations|persist:Error item = self.persistClient->/orderitems/[id](
                dataservice:toTargetType(dataserviceOrderItemEntity, fields, OrderItemWithRelations)
            );
            if item is persist:Error {
                return dsHttp:toGetError(item, "OrderItem", [id]);
            }
            map<anydata> partial = dataservice:toPartial(item, dataserviceOrderItemEntity, fields);
            OrderItemPartial|error converted = partial.cloneWithType();
            if converted is error {
                return dsHttp:toGetError(converted, "OrderItem", [id]);
            }
            return converted;
        }
        OrderItem|persist:Error item = self.persistClient->/orderitems/[id];
        if item is persist:Error {
            return dsHttp:toGetError(item, "OrderItem", [id]);
        }
        return item;
    }

    # Gets the sales order of an order item.
    #
    # + id - The id of the order item
    # + fields - The fields of the sales order to return; the key fields are always returned
    # + return - The sales order, or the error response
    resource function get orderItems/[int id]/salesOrder(string[]? fields = ())
            returns SalesOrder|SalesOrderRelatedPartial|dsHttp:NotFound|dsHttp:InvalidInput|dsHttp:InternalError {
        dataservice:DataserviceError? invalidFields =
            dataservice:checkFields(dataserviceSalesOrderEntity, fields, false);
        if invalidFields is dataservice:DataserviceError {
            return dsHttp:toQueryError(invalidFields, "SalesOrder");
        }
        OrderItem|persist:Error item = self.persistClient->/orderitems/[id];
        if item is persist:Error {
            return dsHttp:toGetError(item, "OrderItem", [id], "get related");
        }
        SalesOrder|persist:Error related = self.persistClient->/salesorders/[item.salesorderId];
        if related is persist:NotFoundError {
            return <dsHttp:NotFound>{body: dataservice:toRelatedNotFoundError(dataserviceOrderItemEntity, "salesOrder", [id])};
        }
        if related is persist:Error {
            return dsHttp:toListError(related, "OrderItem", "get related");
        }
        if fields is string[] {
            SalesOrderRelatedPartial|error partial =
                dataservice:selectFields(related, dataserviceSalesOrderEntity, fields).cloneWithType();
            if partial is error {
                return dsHttp:toListError(partial, "OrderItem", "get related");
            }
            return partial;
        }
        return related;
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
