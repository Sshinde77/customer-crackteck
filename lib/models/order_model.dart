class OrderListModel {
  final List<OrderModel>? orders;

  OrderListModel({this.orders});

  factory OrderListModel.fromJson(Map<String, dynamic> json) {
    final rawOrders = json['orders'];
    return OrderListModel(
      orders: rawOrders is List
          ? rawOrders
                .whereType<Map>()
                .map((e) => OrderModel.fromJson(Map<String, dynamic>.from(e)))
                .toList()
          : null,
    );
  }
}

class OrderModel {
  final int? id;
  final int? customerId;
  final String? orderNumber;
  final int? totalItems;
  final String? subtotal;
  final String? discountAmount;
  final String? couponCode;
  final String? taxAmount;
  final String? shippingCharges;
  final String? grandTotal;
  final String? paymentStatus;
  final String? status;
  final String? orderStatus;
  final String? createdAt;
  final String? deliveredAt;
  final String? expectedDeliveryDate;
  final int? invoiceId;
  final String? invoiceNumber;
  final String? invoicePdf;
  final String? invoiceDocumentPath;
  final bool? isReturnable;
  final bool? rewardAvailable;
  final bool? rewardClaimed;
  final List<OrderItemModel>? items;

  OrderModel({
    this.id,
    this.customerId,
    this.orderNumber,
    this.totalItems,
    this.subtotal,
    this.discountAmount,
    this.couponCode,
    this.taxAmount,
    this.shippingCharges,
    this.grandTotal,
    this.paymentStatus,
    this.status,
    this.orderStatus,
    this.createdAt,
    this.deliveredAt,
    this.expectedDeliveryDate,
    this.invoiceId,
    this.invoiceNumber,
    this.invoicePdf,
    this.invoiceDocumentPath,
    this.isReturnable,
    this.rewardAvailable,
    this.rewardClaimed,
    this.items,
  });

  static int? _tryParseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static String? _readString(dynamic value) {
    if (value == null) return null;
    if (value is String) return value;
    if (value is num || value is bool) return value.toString();
    return null;
  }

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final rewardMap = json['reward'] is Map<String, dynamic>
        ? Map<String, dynamic>.from(json['reward'] as Map<String, dynamic>)
        : json['reward'] is Map
        ? Map<String, dynamic>.from(json['reward'] as Map)
        : const <String, dynamic>{};
    final invoiceMap = json['invoice'] is Map<String, dynamic>
        ? Map<String, dynamic>.from(json['invoice'] as Map<String, dynamic>)
        : json['invoice'] is Map
        ? Map<String, dynamic>.from(json['invoice'] as Map)
        : json['invoice_detail'] is Map<String, dynamic>
        ? Map<String, dynamic>.from(
            json['invoice_detail'] as Map<String, dynamic>,
          )
        : json['invoice_detail'] is Map
        ? Map<String, dynamic>.from(json['invoice_detail'] as Map)
        : json['invoice_details'] is Map<String, dynamic>
        ? Map<String, dynamic>.from(
            json['invoice_details'] as Map<String, dynamic>,
          )
        : json['invoice_details'] is Map
        ? Map<String, dynamic>.from(json['invoice_details'] as Map)
        : json['order_invoice'] is Map<String, dynamic>
        ? Map<String, dynamic>.from(
            json['order_invoice'] as Map<String, dynamic>,
          )
        : json['order_invoice'] is Map
        ? Map<String, dynamic>.from(json['order_invoice'] as Map)
        : const <String, dynamic>{};
    final rawItems =
        json['order_products'] ??
        json['order_items'] ??
        json['orderItems'] ??
        json['items'] ??
        json['products'];

    return OrderModel(
      id: _tryParseInt(json['id']),
      customerId: _tryParseInt(json['customer_id'] ?? json['customerId']),
      orderNumber: _readString(json['order_number'] ?? json['orderNumber']),
      totalItems: _tryParseInt(json['total_items'] ?? json['totalItems']),
      subtotal: _readString(json['subtotal']),
      discountAmount: _readString(json['discount_amount'] ?? json['discount']),
      couponCode: _readString(json['coupon_code'] ?? json['coupon']),
      taxAmount: _readString(json['tax_amount'] ?? json['tax']),
      shippingCharges: _readString(
        json['shipping_charges'] ?? json['shipping'],
      ),
      grandTotal: _readString(
        json['grand_total'] ??
            json['grandTotal'] ??
            json['total_amount'] ??
            json['final_amount'] ??
            json['net_amount'] ??
            json['total'],
      ),
      paymentStatus: _readString(
        json['payment_status'] ?? json['paymentStatus'] ?? json['payment'],
      ),
      status: _readString(json['status']),
      orderStatus: _readString(
        json['order_status'] ?? json['orderStatus'] ?? json['status'],
      ),
      createdAt: _readString(json['created_at'] ?? json['createdAt']),
      deliveredAt: _readString(
        json['delivered_at'] ??
            json['deliveredAt'] ??
            json['delivery_date'] ??
            json['deliveryDate'] ??
            json['order_delivered_at'],
      ),
      expectedDeliveryDate: _readString(
        json['expected_delivery_date'] ??
            json['expectedDeliveryDate'] ??
            json['delivery_expected_at'] ??
            json['deliveryExpectedAt'],
      ),
      invoiceId: _tryParseInt(
        json['invoice_id'] ??
            json['invoiceId'] ??
            json['order_invoice_id'] ??
            invoiceMap['invoice_id'] ??
            invoiceMap['invoiceId'] ??
            invoiceMap['id'],
      ),
      invoiceNumber: _readString(
        json['invoice_number'] ??
            json['invoiceNumber'] ??
            json['order_invoice_number'] ??
            invoiceMap['invoice_number'] ??
            invoiceMap['invoiceNumber'] ??
            invoiceMap['number'],
      ),
      invoicePdf: _readString(
        json['invoice_pdf'] ??
            json['invoicePdf'] ??
            json['pdf_url'] ??
            json['pdf'] ??
            json['order_invoice_pdf'] ??
            invoiceMap['invoice_pdf'] ??
            invoiceMap['invoicePdf'] ??
            invoiceMap['pdf_url'] ??
            invoiceMap['pdf'] ??
            invoiceMap['url'],
      ),
      invoiceDocumentPath: _readString(
        json['invoice_document_path'] ??
            json['invoiceDocumentPath'] ??
            json['order_invoice_document_path'] ??
            invoiceMap['invoice_document_path'] ??
            invoiceMap['invoiceDocumentPath'] ??
            invoiceMap['document_path'] ??
            invoiceMap['documentPath'] ??
            invoiceMap['path'] ??
            invoiceMap['file'] ??
            invoiceMap['url'],
      ),
      isReturnable: _tryParseBool(
        json['is_returnable'] ?? json['isReturnable'],
      ),
      rewardAvailable: _tryParseBool(
        rewardMap['reward_available'] ??
            rewardMap['rewardAvailable'] ??
            json['reward_available'] ??
            json['rewardAvailable'],
      ),
      rewardClaimed: _tryParseBool(
        rewardMap['reward_claimed'] ??
            rewardMap['rewardClaimed'] ??
            json['reward_claimed'] ??
            json['rewardClaimed'],
      ),
      items: rawItems is List
          ? rawItems
                .whereType<Map>()
                .map(
                  (e) => OrderItemModel.fromJson(Map<String, dynamic>.from(e)),
                )
                .toList()
          : null,
    );
  }

  String? get invoiceDownloadPath {
    final documentPath = (invoiceDocumentPath ?? '').trim();
    if (documentPath.isNotEmpty) return documentPath;

    final pdfPath = (invoicePdf ?? '').trim();
    return pdfPath.isEmpty ? null : pdfPath;
  }

  bool get hasInvoicePdf => invoiceDownloadPath != null;
}

class OrderItemModel {
  final int? id;
  final int? productId;
  final String? productName;
  final int? quantity;
  final String? price;
  final bool? rewardAvailable;
  final bool? rewardClaimed;
  final OrderProductModel? product;

  OrderItemModel({
    this.id,
    this.productId,
    this.productName,
    this.quantity,
    this.price,
    this.rewardAvailable,
    this.rewardClaimed,
    this.product,
  });

  static int? _tryParseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static String? _readString(dynamic value) {
    if (value == null) return null;
    if (value is String) return value;
    if (value is num || value is bool) return value.toString();
    return null;
  }

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    final rawProduct =
        json['product'] ??
        json['warehouse_product'] ??
        json['warehouseProduct'] ??
        json['product_details'] ??
        json['productDetails'];
    final productMap = rawProduct is Map
        ? Map<String, dynamic>.from(rawProduct)
        : null;

    return OrderItemModel(
      id: _tryParseInt(json['id']),
      productId: _tryParseInt(json['product_id'] ?? json['productId']),
      productName: _readString(
        json['product_name'] ?? json['name'] ?? json['title'],
      ),
      quantity: _tryParseInt(
        json['qty'] ?? json['quantity'] ?? json['order_qty'],
      ),
      price: _readString(
        json['price'] ?? json['unit_price'] ?? json['final_price'],
      ),
      rewardAvailable: _tryParseBool(
        json['reward_available'] ?? json['rewardAvailable'],
      ),
      rewardClaimed: _tryParseBool(
        json['reward_claimed'] ?? json['rewardClaimed'],
      ),
      product: productMap != null
          ? OrderProductModel.fromJson(productMap)
          : null,
    );
  }
}

class OrderProductModel {
  final int? id;
  final String? productName;
  final String? mainProductImage;
  final String? finalPrice;

  OrderProductModel({
    this.id,
    this.productName,
    this.mainProductImage,
    this.finalPrice,
  });

  static int? _tryParseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static String? _readString(dynamic value) {
    if (value == null) return null;
    if (value is String) return value;
    if (value is num || value is bool) return value.toString();
    return null;
  }

  factory OrderProductModel.fromJson(Map<String, dynamic> json) {
    return OrderProductModel(
      id: _tryParseInt(json['id']),
      productName: _readString(
        json['product_name'] ?? json['name'] ?? json['title'],
      ),
      mainProductImage: _readString(
        json['main_product_image'] ?? json['image'] ?? json['product_image'],
      ),
      finalPrice: _readString(
        json['final_price'] ?? json['selling_price'] ?? json['price'],
      ),
    );
  }
}

bool? _tryParseBool(dynamic value) {
  if (value == null) return null;
  if (value is bool) return value;
  if (value is num) return value != 0;

  final normalized = value.toString().trim().toLowerCase();
  if (normalized.isEmpty) return null;
  if (normalized == '1' || normalized == 'true' || normalized == 'yes') {
    return true;
  }
  if (normalized == '0' || normalized == 'false' || normalized == 'no') {
    return false;
  }
  return null;
}
