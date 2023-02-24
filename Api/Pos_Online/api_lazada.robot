*** Settings ***
Library           JSONLibrary
Library           RequestsLibrary
Library           DateTime
Library           StringFormat
Library           ../../Common/Lib/authorize.py
Resource          ../api_access.robot
Resource          api_pos.robot
*** Variables ***
#${endpoint_lazada_pos_tool}                     https://kvpos.com:57823
${endpoint_lazada_create_order_info}        /mock/order/create-order-info
${endpoint_lazada_update_order_status}      /mock/order/update-order-status
*** Keywords ***
Lấy tất cả danh sách hàng hóa lỗi sàn Lazada
    ${path}    set variable     /omnichannel/getProductSyncError?channelIds=&top=20&skip=0&channelType=1&ErrorType=&ProductSearchTerm=
    # GET req
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json    retailer=${RETAILER_NAME}    Accept=*/*
    Create Session    lolo1    ${CHANNEL_API}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Get request     lolo1    ${path}     headers=${headers}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]     ${resp1}

Tạo đơn hàng sàn Lazada Pos Online
    [Documentation]     ĐỂ TẠO đơn nhà bán tự giao chuyển trường: shipping_provider_type => seller_own_fleet
    [Arguments]    ${shop_id}      ${order_status}    ${tracking_code}=111
    ${rand_str}       generate random string    10
    ${rand_num}       generate random string    8    [NUMBERS]
    ${first_name}     catenate    FIRST_NAME_${rand_str}
    ${last_name}      catenate    LAST_NAME_${rand_str}
    ${dia_chi}      catenate    AUTO_ADDRESS_${rand_str}
    ${phuong_xa}    catenate    AUTO_ADDRESS2_${rand_str}
    ${dien_thoai}   catenate    09${rand_num}
    ${order_number}     Generate Random String      8     [NUMBERS]
    ${data_str}    set variable   { "shop_id": ${shop_id }, "order": { "voucher": "0.00", "warehouse_code": "dropshipping", "order_number": ${order_number}, "voucher_code": "3432", "gift_option": "0", "shipping_fee_discount_platform": "0.00", "customer_last_name": "${last_name}", "promised_shipping_times": "2017-03-24 16:09:22", "price": "99.00", "national_registration_number": "1123", "shipping_fee_original": "0.00", "payment_method": "COD", "customer_first_name": "${first_name}", "shipping_fee_discount_seller": "0.00", "shipping_fee": "0.00", "branch_number": "2222", "tax_code": "1234", "items_count": "1", "delivery_info": "1", "statuses": [ "delivered", "delivered" ], "address_billing": { "country": "Singapore", "address3": "address3", "address2": "address2", "city": "Singapore-Central", "phone": "${dien_thoai}", "address1": "${dia_chi}", "post_code": "239195", "phone2": "${dien_thoai}", "last_name": "${last_name}", "address5": "address5", "address4": "address4", "first_name": "${first_name}" }, "extra_attributes": "{\\"TaxInvoiceRequested\\":\\"true\\"}", "order_id": ${order_number}, "gift_message": "Gift", "remarks": "remarks", "address_shipping": { "country": "Singapore", "address3": "address3", "address2": "address2", "city": "Singapore-Central", "phone": "94236248", "address1": "${dia_chi}", "post_code": "247979", "phone2": "1******2", "last_name": "${last_name}", "address5": "1******2", "address4": "address4", "first_name": "${first_name}" } }, "items": [ { "pick_up_store_info": { "pick_up_store_address": "Ali Center, Shenzhen", "pick_up_store_name": "Alibaba", "pick_up_store_open_hour": [ "[\\"Sunday 9: 00-18: 00\\", \\"Mondday,Tuesday,Wendnesday,Thursday,Friday 8: 00-20: 00\\"]", "[\\"Sunday 9: 00-18: 00\\", \\"Mondday,Tuesday,Wendnesday,Thursday,Friday 8: 00-20: 00\\"]" ], "pick_up_store_code": "d4b04804-9192-4a8c-8ed1-5ebcd7d3c067" }, "tax_amount": "6.48", "reason": "reason", "sla_time_stamp": "2019-06-24T23:59:59+08:00", "voucher_seller": "0.00", "purchase_order_id": "3454", "voucher_code_seller": "X234", "voucher_code": "X3453", "package_id": "345", "buyer_id": "1001", "variation": "1", "product_id": "12345", "voucher_code_platform": "Y123", "purchase_order_number": "345345", "sku": "BRSD#02", "order_type": "Normal", "invoice_number": "1342", "cancel_return_initiator": "", "shop_sku": "BE494HLAAUE3SGAMZ-39898", "is_reroute": "0", "stage_pay_status": "unpaid", "sku_id": "666", "tracking_code_pre": "", "order_item_id": "98108", "shop_id": "${shop_id}", "order_flag": "GUARANTEE", "is_fbl": "0", "name": "Bean Rester Dooby Red", "delivery_option_sof": "0", "order_id": "31202", "status": "${order_status}", "product_main_image": "http://th-live-02.slatic.net/p/3/jianyue-7699-09550735-ccd244666871f12a523c77d68cd76d74-catalog.jpg", "voucher_platform": "0.00", "paid_price": "99.00", "product_detail_url": "http://www.lazada.co.th/535590.html", "warehouse_code": "WH-01", "promised_shipping_time": "2014-10-15 19:12:15 +0800", "shipping_type": "Dropshipping", "voucher_seller_lpi": "0.00", "shipping_fee_discount_platform": "0.00", "wallet_credits": "0.00", "currency": "SGD", "shipping_provider_type": "STANDART", "voucher_platform_lpi": "0.00", "shipping_fee_original": "0.00", "item_price": "99.00", "is_digital": "0", "shipping_service_cost": "0", "tracking_code": "${tracking_code}", "shipping_fee_discount_seller": "0.00", "shipping_amount": "0.00", "reason_detail": "reason detail", "return_status": "1", "shipment_provider": "LEL", "voucher_amount": "0.00", "digital_delivery_info": "delivery", "extra_attributes": "null" }, { "pick_up_store_info": { "pick_up_store_address": "Ali Center, Shenzhen", "pick_up_store_name": "Alibaba", "pick_up_store_open_hour": [ "[\\"Sunday 9: 00-18: 00\\", \\"Mondday,Tuesday,Wendnesday,Thursday,Friday 8: 00-20: 00\\"]", "[\\"Sunday 9: 00-18: 00\\", \\"Mondday,Tuesday,Wendnesday,Thursday,Friday 8: 00-20: 00\\"]" ], "pick_up_store_code": "d4b04804-9192-4a8c-8ed1-5ebcd7d3c067" }, "tax_amount": "6.48", "reason": "reason", "sla_time_stamp": "2019-06-24T23:59:59+08:00", "voucher_seller": "0.00", "purchase_order_id": "3454", "voucher_code_seller": "X234", "voucher_code": "X3453", "package_id": "345", "buyer_id": "1001", "variation": "1", "product_id": "12345", "voucher_code_platform": "Y123", "purchase_order_number": "345345", "sku": "BRSD#02", "order_type": "Normal", "invoice_number": "1342", "cancel_return_initiator": "", "shop_sku": "BE494HLAAUE3SGAMZ-39898", "is_reroute": "0", "stage_pay_status": "unpaid", "sku_id": "666", "tracking_code_pre": "", "order_item_id": "98108", "shop_id": "dawen dp", "order_flag": "GUARANTEE", "is_fbl": "0", "name": "Bean Rester Dooby Red", "delivery_option_sof": "0", "order_id": "31202", "status": "${order_status}", "product_main_image": "http://th-live-02.slatic.net/p/3/jianyue-7699-09550735-ccd244666871f12a523c77d68cd76d74-catalog.jpg", "voucher_platform": "0.00", "paid_price": "99.00", "product_detail_url": "http://www.lazada.co.th/535590.html", "warehouse_code": "WH-01", "promised_shipping_time": "2014-10-15 19:12:15 +0800", "shipping_type": "Dropshipping", "voucher_seller_lpi": "0.00", "shipping_fee_discount_platform": "0.00", "wallet_credits": "0.00", "currency": "SGD", "shipping_provider_type": "STANDART", "voucher_platform_lpi": "0.00", "shipping_fee_original": "0.00", "item_price": "99.00", "is_digital": "0", "shipping_service_cost": "0", "tracking_code": "${tracking_code}", "shipping_fee_discount_seller": "0.00", "shipping_amount": "0.00", "reason_detail": "reason detail", "return_status": "1", "shipment_provider": "LEL", "voucher_amount": "0.00", "digital_delivery_info": "delivery", "extra_attributes": null } ] }
    #    Log    ${data_str}
    ${headers}    Create Dictionary    Content-Type=application/json
    Create Session    lolo      ${endpoint_lazada_pos_tool}        verify=True       max_retries=${max_retries}
    FOR      ${time}     IN RANGE      5
        ${resp}=    Post Request    lolo    ${endpoint_lazada_create_order_info}   data=${data_str}    headers=${headers}
        Exit For Loop If    '${resp.status_code}'=='200'
    END
    Log    ${resp.request.body}
    Log    ${resp.text}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200
    ${info}    create dictionary
    ...    dia_chi=${dia_chi}
    ...    phuong_xa=${phuong_xa}
    ...    dien_thoai=${dien_thoai}
    ...    ma_dh_lazada=${order_number}
    [Return]    ${info}     ${resp}

Tạo đơn hàng sàn Lazada Pos Online với 2 sản phẩm khác nhau
    [Arguments]    ${shop_id}      ${order_status}    ${tracking_code}=111
    ${rand_str}       generate random string    10
    ${rand_num}       generate random string    8    [NUMBERS]
    ${first_name}     catenate    FIRST_NAME_${rand_str}
    ${last_name}      catenate    LAST_NAME_${rand_str}
    ${dia_chi}      catenate    AUTO_ADDRESS_${rand_str}
    ${phuong_xa}    catenate    AUTO_ADDRESS2_${rand_str}
    ${dien_thoai}   catenate    09${rand_num}
    ${order_number}     Generate Random String      8     [NUMBERS]
    ${order_id_1}     Generate Random String      8     [NUMBERS]
    ${order_id_2}     Generate Random String      8     [NUMBERS]
    ${data_str}    set variable    { \"shop_id\":\"${shop_id }\", \"order\": { \"voucher\": \"25000.00\", \"warehouse_code\": \"dropshipping\", \"order_number\": ${order_number}, \"voucher_code\": \"3432\", \"shipping_fee_discount_platform\": \"100.00\", \"customer_last_name\": \"${last_name}\", \"promised_shipping_times\": \"2017-03-24 16:09:22\", \"price\": \"199.00\", \"national_registration_number\": \"1123\", \"shipping_fee_original\": \"50000.00\", \"payment_method\": \"COD\", \"customer_first_name\": \"${first_name}\", \"shipping_fee_discount_seller\": \"15.00\", \"shipping_fee\": \"2000.00\", \"branch_number\": \"2222\", \"tax_code\": \"1234\", \"items_count\": \"1\", \"delivery_info\": \"1\", \"statuses\": [ \"pending\", \"pending\" ], \"address_billing\": { \"country\": \"Singapore\", \"address3\": \"address3\", \"address2\": \"address2\", \"city\": \"Singapore-Central\", \"phone\": \"${dien_thoai}\", \"address1\": \"${dia_chi}\", \"post_code\": \"239195\", \"phone2\": \"${dien_thoai}\", \"last_name\": \"${last_name}\", \"address5\": \"address5\", \"address4\": \"address4\", \"first_name\": \"${first_name}\" }, \"extra_attributes\": \"{\\"TaxInvoiceRequested\\":\\"true\\"}\", \"order_id\": \"${order_number}\", \"gift_message\": \"Gift msg \", \"remarks\": \"remarks\", \"address_shipping\": { \"country\": \"Singapore\", \"address3\": \"address3\", \"address2\": \"address2\", \"city\": \"Singapore-Central\", \"phone\": \"94236248\", \"address1\": \"${dia_chi}\", \"post_code\": \"247979\", \"phone2\": \"1******2\", \"last_name\": \"${last_name}\", \"address5\": \"1******2\", \"address4\": \"address4\", \"first_name\": \"${first_name}\" } }, \"items\": [ { \"pick_up_store_info\": { \"pick_up_store_address\": \"Ali Center, Shenzhen\", \"pick_up_store_name\": \"Alibaba\", \"pick_up_store_open_hour\": [ \"[\\"Sunday 9:00-18:00\\", \\"Mondday,Tuesday,Wendnesday,Thursday,Friday 8:00-20:00\\"]\", \"[\\"Sunday 9:00-18:00\\", \\"Mondday,Tuesday,Wendnesday,Thursday,Friday 8:00-20:00\\"]\" ], \"pick_up_store_code\": \"d4b04804-9192-4a8c-8ed1-5ebcd7d3c067\" }, \"tax_amount\": \"6.48\", \"reason\": \"reason\", \"sla_time_stamp\": \"2023-02-24T23:59:59+08:00\", \"voucher_seller\": \"0.00\", \"purchase_order_id\": \"3454\", \"voucher_code_seller\": \"X234\", \"voucher_code\": \"X3453\", \"package_id\": \"\", \"buyer_id\": \"1001\", \"variation\": \"phân loại màu sắc\", \"product_id\": \"2351498910\", \"voucher_code_platform\": \"Y123\", \"purchase_order_number\": \"345345\", \"sku\": \"BRSD#02\", \"order_type\": \"Normal\", \"invoice_number\": \"1342\", \"cancel_return_initiator\": \"\", \"shop_sku\": \"BE494HLAAUE3SGAMZ-39898\", \"is_reroute\": \"0\", \"stage_pay_status\": \"unpaid\", \"sku_id\": \"moimoi12311\", \"tracking_code_pre\": \"\", \"order_item_id\": \"98108\", \"shop_id\": \"${shop_id}\", \"order_flag\": \"GUARANTEE\", \"is_fbl\": \"0\", \"name\": \"mũ bảo hiểm\", \"delivery_option_sof\": \"0\", \"order_id\": \"${order_id_1}\", \"status\": \"${order_status}\", \"product_main_image\": \"https://kynguyenlamdep.com/wp-content/uploads/2020/01/bau-troi.jpg\", \"voucher_platform\": \"0.00\", \"paid_price\": \"99.00\", \"product_detail_url\": \"http://www.lazada.co.th/535590.html\", \"warehouse_code\": \"WH-01\", \"promised_shipping_time\": \"2014-10-15 19:12:15 +0800\", \"shipping_type\": \"Dropshipping\", \"voucher_seller_lpi\": \"0.00\", \"shipping_fee_discount_platform\": \"0.00\", \"wallet_credits\": \"0.00\", \"currency\": \"SGD\", \"shipping_provider_type\": \"STANDART\", \"voucher_platform_lpi\": \"0.00\", \"shipping_fee_original\": \"0.00\", \"item_price\": \"99.00\", \"is_digital\": \"0\", \"shipping_service_cost\": \"0\", \"tracking_code\": \"${tracking_code}\", \"shipping_fee_discount_seller\": \"0.00\", \"shipping_amount\": \"0.00\", \"reason_detail\": \"reason detail\", \"return_status\": \"1\", \"shipment_provider\": \"\", \"voucher_amount\": \"0.00\", \"digital_delivery_info\": \"delivery\", \"extra_attributes\": \"null\" }, { \"pick_up_store_info\": { \"pick_up_store_address\": \"Ali Center, Shenzhen\", \"pick_up_store_name\": \"Alibaba\", \"pick_up_store_open_hour\": [ \"[\\"Sunday 9:00-18:00\\", \\"Mondday,Tuesday,Wendnesday,Thursday,Friday 8:00-20:00\\"]\", \"[\\"Sunday 9:00-18:00\\", \\"Mondday,Tuesday,Wendnesday,Thursday,Friday 8:00-20:00\\"]\" ], \"pick_up_store_code\": \"d4b04804-9192-4a8c-8ed1-5ebcd7d3c067\" }, \"tax_amount\": \"6.48\", \"reason\": \"reason\", \"sla_time_stamp\": \"2023-02-24T23:59:59+08:00\", \"voucher_seller\": \"0.00\", \"purchase_order_id\": \"3454\", \"voucher_code_seller\": \"X234\", \"voucher_code\": \"X3453\", \"package_id\": \"\", \"buyer_id\": \"1001\", \"variation\": \"phân loại 1\", \"product_id\": \"2351498915\", \"voucher_code_platform\": \"Y123\", \"purchase_order_number\": \"345345\", \"sku\": \"BRSD#02\", \"order_type\": \"Normal\", \"invoice_number\": \"1342\", \"cancel_return_initiator\": \"\", \"shop_sku\": \"BE494HLAAUE3SGAMZ-39898\", \"is_reroute\": \"0\", \"stage_pay_status\": \"unpaid\", \"sku_id\": \"moimoi\", \"tracking_code_pre\": \"\", \"order_item_id\": \"98111\", \"shop_id\": \"200165964007\", \"order_flag\": \"GUARANTEE\", \"is_fbl\": \"0\", \"name\": \"Magic For All Icons UT Áo Thun Ngắn Tay\", \"delivery_option_sof\": \"0\", \"order_id\": \"${order_id_2}\", \"status\": \"${order_status}\", \"product_main_image\": \"https://image.uniqlo.com/UQ/ST3/AsianCommon/imagesgoods/424600/item/goods_09_424600.jpg?width=750\", \"voucher_platform\": \"0.00\", \"paid_price\": \"99.00\", \"product_detail_url\": \"http://www.lazada.co.th/535590.html\", \"warehouse_code\": \"WH-01\", \"promised_shipping_time\": \"2014-10-15 19:12:15 +0800\", \"shipping_type\": \"Dropshipping\", \"voucher_seller_lpi\": \"0.00\", \"shipping_fee_discount_platform\": \"0.00\", \"wallet_credits\": \"0.00\", \"currency\": \"SGD\", \"shipping_provider_type\": \"STANDART\", \"voucher_platform_lpi\": \"0.00\", \"shipping_fee_original\": \"0.00\", \"item_price\": \"99.00\", \"is_digital\": \"0\", \"shipping_service_cost\": \"0\", \"tracking_code\": \"${tracking_code}\", \"shipping_fee_discount_seller\": \"0.00\", \"shipping_amount\": \"0.00\", \"reason_detail\": \"reason detail\", \"return_status\": \"1\", \"shipment_provider\": \"\", \"voucher_amount\": \"0.00\", \"digital_delivery_info\": \"delivery\", \"extra_attributes\": \"null\" } ] }
    Log    ${data_str}
    ${headers}    Create Dictionary    Content-Type=application/json
    Create Session    lolo      ${endpoint_lazada_pos_tool}        verify=True       max_retries=${max_retries}
    FOR      ${time}     IN RANGE      5
        ${resp}=    Post Request    lolo    ${endpoint_lazada_create_order_info}   data=${data_str}    headers=${headers}
        Exit For Loop If    '${resp.status_code}'=='200'
    END
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200
    ${info}    create dictionary
    ...    dia_chi=${dia_chi}
    ...    phuong_xa=${phuong_xa}
    ...    dien_thoai=${dien_thoai}
    ...    ma_dh_lazada=${order_number}
    [Return]    ${info}     ${resp}

Tạo đơn hàng yêu cầu hủy sàn Lazada Pos Online
    [Arguments]    ${shop_id}      ${order_status}      ${cancel_status}    ${tracking_code}=111
    ${rand_str}       generate random string    10
    ${rand_num}       generate random string    8    [NUMBERS]
    ${first_name}     catenate    FIRST_NAME_${rand_str}
    ${last_name}      catenate    LAST_NAME_${rand_str}
    ${dia_chi}      catenate    AUTO_ADDRESS_${rand_str}
    ${phuong_xa}    catenate    AUTO_ADDRESS2_${rand_str}
    ${dien_thoai}   catenate    09${rand_num}
    ${order_number}     Generate Random String      8     [NUMBERS]
    ${data_str}    set variable   { "shop_id": ${shop_id }, "order": { "voucher": "0.00", "warehouse_code": "dropshipping", "order_number": ${order_number}, "voucher_code": "3432", "gift_option": "0", "shipping_fee_discount_platform": "0.00", "customer_last_name": "${last_name}", "promised_shipping_times": "2017-03-24 16:09:22", "price": "99.00", "national_registration_number": "1123", "shipping_fee_original": "0.00", "payment_method": "COD", "customer_first_name": "${first_name}", "shipping_fee_discount_seller": "0.00", "shipping_fee": "0.00", "branch_number": "2222", "tax_code": "1234", "items_count": "1", "delivery_info": "1", "statuses": [ "delivered", "delivered" ], "address_billing": { "country": "Singapore", "address3": "address3", "address2": "address2", "city": "Singapore-Central", "phone": "${dien_thoai}", "address1": "${dia_chi}", "post_code": "239195", "phone2": "${dien_thoai}", "last_name": "${last_name}", "address5": "address5", "address4": "address4", "first_name": "${first_name}" }, "extra_attributes": "{\\"TaxInvoiceRequested\\":\\"true\\"}", "order_id": ${order_number}, "gift_message": "Gift", "remarks": "remarks", "address_shipping": { "country": "Singapore", "address3": "address3", "address2": "address2", "city": "Singapore-Central", "phone": "94236248", "address1": "${dia_chi}", "post_code": "247979", "phone2": "1******2", "last_name": "${last_name}", "address5": "1******2", "address4": "address4", "first_name": "${first_name}" } }, "items": [ { "pick_up_store_info": { "pick_up_store_address": "Ali Center, Shenzhen", "pick_up_store_name": "Alibaba", "pick_up_store_open_hour": [ "[\\"Sunday 9: 00-18: 00\\", \\"Mondday,Tuesday,Wendnesday,Thursday,Friday 8: 00-20: 00\\"]", "[\\"Sunday 9: 00-18: 00\\", \\"Mondday,Tuesday,Wendnesday,Thursday,Friday 8: 00-20: 00\\"]" ], "pick_up_store_code": "d4b04804-9192-4a8c-8ed1-5ebcd7d3c067" }, "tax_amount": "6.48", "reason": "reason", "sla_time_stamp": "2019-06-24T23:59:59+08:00", "voucher_seller": "0.00", "purchase_order_id": "3454", "voucher_code_seller": "X234", "voucher_code": "X3453", "package_id": "345", "buyer_id": "1001", "variation": "1", "product_id": "12345", "voucher_code_platform": "Y123", "purchase_order_number": "345345", "sku": "BRSD#02", "order_type": "Normal", "invoice_number": "1342", "cancel_return_initiator": "${cancel_status}", "shop_sku": "BE494HLAAUE3SGAMZ-39898", "is_reroute": "0", "stage_pay_status": "unpaid", "sku_id": "666", "tracking_code_pre": "", "order_item_id": "98108", "shop_id": "${shop_id}", "order_flag": "GUARANTEE", "is_fbl": "0", "name": "Bean Rester Dooby Red", "delivery_option_sof": "0", "order_id": "31202", "status": "${order_status}", "product_main_image": "http://th-live-02.slatic.net/p/3/jianyue-7699-09550735-ccd244666871f12a523c77d68cd76d74-catalog.jpg", "voucher_platform": "0.00", "paid_price": "99.00", "product_detail_url": "http://www.lazada.co.th/535590.html", "warehouse_code": "WH-01", "promised_shipping_time": "2014-10-15 19:12:15 +0800", "shipping_type": "Dropshipping", "voucher_seller_lpi": "0.00", "shipping_fee_discount_platform": "0.00", "wallet_credits": "0.00", "currency": "SGD", "shipping_provider_type": "STANDART", "voucher_platform_lpi": "0.00", "shipping_fee_original": "0.00", "item_price": "99.00", "is_digital": "0", "shipping_service_cost": "0", "tracking_code": "${tracking_code}", "shipping_fee_discount_seller": "0.00", "shipping_amount": "0.00", "reason_detail": "reason detail", "return_status": "1", "shipment_provider": "LEL", "voucher_amount": "0.00", "digital_delivery_info": "delivery", "extra_attributes": "null" }, { "pick_up_store_info": { "pick_up_store_address": "Ali Center, Shenzhen", "pick_up_store_name": "Alibaba", "pick_up_store_open_hour": [ "[\\"Sunday 9: 00-18: 00\\", \\"Mondday,Tuesday,Wendnesday,Thursday,Friday 8: 00-20: 00\\"]", "[\\"Sunday 9: 00-18: 00\\", \\"Mondday,Tuesday,Wendnesday,Thursday,Friday 8: 00-20: 00\\"]" ], "pick_up_store_code": "d4b04804-9192-4a8c-8ed1-5ebcd7d3c067" }, "tax_amount": "6.48", "reason": "reason", "sla_time_stamp": "2019-06-24T23:59:59+08:00", "voucher_seller": "0.00", "purchase_order_id": "3454", "voucher_code_seller": "X234", "voucher_code": "X3453", "package_id": "345", "buyer_id": "1001", "variation": "1", "product_id": "12345", "voucher_code_platform": "Y123", "purchase_order_number": "345345", "sku": "BRSD#02", "order_type": "Normal", "invoice_number": "1342", "cancel_return_initiator": "${cancel_status}", "shop_sku": "BE494HLAAUE3SGAMZ-39898", "is_reroute": "0", "stage_pay_status": "unpaid", "sku_id": "666", "tracking_code_pre": "", "order_item_id": "98108", "shop_id": "dawen dp", "order_flag": "GUARANTEE", "is_fbl": "0", "name": "Bean Rester Dooby Red", "delivery_option_sof": "0", "order_id": "31202", "status": "${order_status}", "product_main_image": "http://th-live-02.slatic.net/p/3/jianyue-7699-09550735-ccd244666871f12a523c77d68cd76d74-catalog.jpg", "voucher_platform": "0.00", "paid_price": "99.00", "product_detail_url": "http://www.lazada.co.th/535590.html", "warehouse_code": "WH-01", "promised_shipping_time": "2014-10-15 19:12:15 +0800", "shipping_type": "Dropshipping", "voucher_seller_lpi": "0.00", "shipping_fee_discount_platform": "0.00", "wallet_credits": "0.00", "currency": "SGD", "shipping_provider_type": "STANDART", "voucher_platform_lpi": "0.00", "shipping_fee_original": "0.00", "item_price": "99.00", "is_digital": "0", "shipping_service_cost": "0", "tracking_code": "${tracking_code}", "shipping_fee_discount_seller": "0.00", "shipping_amount": "0.00", "reason_detail": "reason detail", "return_status": "1", "shipment_provider": "LEL", "voucher_amount": "0.00", "digital_delivery_info": "delivery", "extra_attributes": null } ] }
    #    Log    ${data_str}
    ${headers}    Create Dictionary    Content-Type=application/json
    Create Session    lolo      ${endpoint_lazada_pos_tool}        verify=True        max_retries=${max_retries}
    FOR      ${time}     IN RANGE      5
        ${resp}=    Post Request    lolo    ${endpoint_lazada_create_order_info}   data=${data_str}    headers=${headers}
        Exit For Loop If    '${resp.status_code}'=='200'
    END
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200
    ${info}    create dictionary
    ...    dia_chi=${dia_chi}
    ...    phuong_xa=${phuong_xa}
    ...    dien_thoai=${dien_thoai}
    ...    ma_dh_lazada=${order_number}
    [Return]    ${info}     ${resp}

Cập nhật trạng thái đơn hàng lazada
    [Documentation]     1. CHƯA XỬ LÝ: order_status = pending,repacked
    ...    2. ĐÃ XỬ LÝ : order_status = packed,ready_to_ship
    [Arguments]    ${shop_id}       ${get_ma_dh_lazada}        ${order_Status}
    ${headers}    Create Dictionary    Content-Type=application/json
    ${data_update_stt}    Set Variable    { "order_id": ${get_ma_dh_lazada}, "shop_id": ${shop_id}, "status": "${order_Status}" }
    Log    ${data_update_stt}
    Create Session    lolo1    ${endpoint_lazada_pos_tool}   verify=True     max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    ${endpoint_lazada_update_order_status}   data=${data_update_stt}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200

Lấy chi tiết thông tin trạng thái đơn hàng lazada
    [Documentation]   Lấy thông tin trạng thái đơn hàng
    [Arguments]         ${order_id}
    ${app_key}        set variable      101343
    ${access_token}   Set Variable      50000301b30rW1peWiCwgpT1GhjwpXlQUGcZ8TOiRv1ccbfc6basoO4vhwqOwh
    ${sign}           set variable      25E79641AF49857B4D68F1B50D71DAB0BD82A4D576AC70A58E4E97697DA734F7
    ${sign_method}    set variable      sha256&timestamp=1646128559635&
    ${path_lazada_get_order}    set variable    /rest/order/get?app_key=${app_key}&access_token=${access_token}&order_id=${order_id}&sign=${sign}&sign_method=${sign_method}
    ${headers}      Create Dictionary    kv-shop-id=200165964007
    create session    lolo1     ${endpoint_lazada_pos_tool}   verify=True     max_retries=${max_retries}
    ${resp1}=   get request    lolo1   ${path_lazada_get_order}    headers=${headers}
    log    ${resp1.request.body}
    log    ${resp1.json()}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200
    ${created_at}    Get data from response json     ${resp1.json()}      $..created_at
    set test variable    ${created_at}       ${created_at}
    ${price}        Get data from response json    ${resp1.json()}      $..price
    set test variable    ${price}       ${price}
    ${get_shipping_carrier}     Get data from response json    ${resp1.json()}      $..order_items.[1].warehouse_code
    set test variable    ${get_shipping_carrier}    ${get_shipping_carrier}

Xác nhận đơn lazada qua api
    [Arguments]    ${order_id}      ${shop_id}      ${list_order_item_id}
    ${order_item_id_1}      set variable        ${list_order_item_id}[0]
    ${order_item_id_2}      set variable        ${list_order_item_id}[1]
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${data}       catenate          {"orders":[{"ShopId":${shop_id},"OrderId":"${order_id}","Items":[{"order_item_id":${order_item_id_1}},{"order_item_id":${order_item_id_2}}]}]}
    Create Session    api    ${endpoint_kvpos_oders}    verify=True       max_retries=${max_retries}
    ${resp}=    Post Request    api    orders/pack-orders   data=${data}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200

Xác nhận đơn lazada qua api với sản phẩm đầu tiên trong đơn hàng
    [Arguments]    ${order_id}      ${shop_id}      ${list_order_item_id}
    ${order_item_id_1}      set variable        ${list_order_item_id}[0]
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${data}       catenate          {"orders":[{"ShopId":${shop_id},"OrderId":"${order_id}","Items":[{"order_item_id":${order_item_id_1}}]}]}
    Create Session    api    ${endpoint_kvpos_oders}    verify=True      max_retries=${max_retries}
    ${resp}=    Post Request    api    orders/pack-orders   data=${data}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200

'Sẵn sàng giao' đơn hàng lazada trong tab Đã xử lý qua API
    [Arguments]      ${shop_id}     ${order_id}    ${list_order_item_id}
    ${order_item_id_1}      set variable        ${list_order_item_id}[0]
    ${order_item_id_2}      set variable        ${list_order_item_id}[1]
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json       retailer=${RETAILER_NAME}   BranchId=${BRANCH_ID}
    ${data}     set variable    {"orders":[{"ShopId":${shop_id},"OrderId":"${order_id}","Items":[{"order_item_id":${order_item_id_1}},{"order_item_id":${order_item_id_2}}],"ShipmentProvider":"LEL","TrackingCode":"111"}]}
    Create Session    api    ${endpoint_kvpos_oders}    verify=True      max_retries=${max_retries}
    ${resp}=    Post Request    api    /orders/rts-lazada   data=${data}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200

Tạo thông tin vận chuyển qua API
    [Documentation]     Trường hợp detail_type": "ready_to "Hiển thị Trạng thái đơn" "Hoàn tất đóng gói"
    ...                 trường hợp detail_type": "ship_info" Hiển thị trạng thái đơn trong quá trình giao
    ...                 trường hợp detail_type": "delivered" Hiển thị trạng thái đơn Trạng thái đơn Giao hàng thành công
    [Arguments]    ${shop_id}       ${order_id}        ${detail_type}
    ${headers}    Create Dictionary    Content-Type=application/json;charset=utf-8
    run Keyword If    '${detail_type}' == 'ready_to'    Set Test Variable     ${data}    { "result": { "not_success": false, "success": true, "module": [ { "package_detail_info_list": [ { "ofc_package_id": "OP01792020707579", "tracking_number": "EL991169079VN", "logistic_detail_info_list": [ { "status_code": "1200", "proof_images": [], "detail_type": "ready_to", "receive_time": 0, "description": "Kiện hàng của bạn đã hoàn tất đóng gói và sẵn sàng bàn giao cho đơn vị vận chuyển ", "title": "Hoàn tất đóng gói", "event_time": 1527159138724 } ] } ] } ], "error_code": {}, "repeated": false, "retry": false }, "code": "0", "order_id": ${order_id}, "shop_id": ${shop_id}, "request_id": "2101747416480211179544338" }
    run Keyword If    '${detail_type}' == 'ship_info'   Set Test Variable     ${data}    { "result": { "not_success": false, "success": true, "module": [ { "package_detail_info_list": [ { "ofc_package_id": "OP01792020707579", "tracking_number": "EL991169079VN", "logistic_detail_info_list": [ { "status_code": "100103", "proof_images": [], "detail_type": "ship_info", "receive_time": 0, "description": "Kiện hàng của bạn đã đến trạm giao hàng ", "title": "Đã đến trạm giao hàng ", "event_time": 1527220383000 } ] } ] } ], "error_code": {}, "repeated": false, "retry": false }, "code": "0", "order_id": ${order_id}, "shop_id": ${shop_id}, "request_id": "2101747416480211179544338" }
    run Keyword If    '${detail_type}' == 'delivered'   Set Test Variable     ${data}    { "result": { "not_success": false, "success": true, "module": [ { "package_detail_info_list": [ { "ofc_package_id": "OP01792020707579", "tracking_number": "EL991169079VN", "logistic_detail_info_list": [ { "status_code": "1300", "proof_images": [], "detail_type": "shipped", "receive_time": 0, "title": "Giao hàng thành công ", "event_time": 1527220383000 } ] } ] } ], "error_code": {}, "repeated": false, "retry": false }, "code": "0", "order_id": ${order_id}, "shop_id": ${shop_id}, "request_id": "2101747416480211179544338" }
    Log    ${data}
    Create Session    lolo1    ${endpoint_lazada_pos_tool}   verify=True     max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    /mock/order/update-order-trace   data=${data}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.text}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]    ${resp1}

Hủy đơn hàng theo mã đơn hàng với lý do hết hàng
    [Arguments]    ${shop_id}     ${order_id}
    ${order_item_id_1}      set variable        ${list_order_item_id}[0]
    ${headers}    Create Dictionary     Authorization=${bearertoken}     Content-Type=application/json;charset=utf-8
    ${data}       set variable         {"orderId":"${order_id}","shopId":${shop_id},"platform":"LazadaOrder","reasonDetail":"Hết hàng","reasonId":10000007,"orderItemIds":[${order_item_id_1}],"TotalPrice":99}
    Log    ${data}
    Create Session    lolo1    ${endpoint_kvpos_oders}   verify=True     max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    /orders/${order_id}/lazada/cancel   data=${data}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.text}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]    ${resp1}

API create reverse info
    [Documentation]    phải gọi API 'Tạo đơn hàng sàn Lazada Pos Online' trước
    [Arguments]    ${shop_id}     ${order_id}
    ${timestamp}=    get timestamp
    ${date}    get time
    ${time_return}    subtract time from date       ${date}    1 days
    ${time_return}    convert date     ${time_return}       result_format=%d.%m.%Y
    ${return_order_line_gmt_create}    convert_date_string_to_timestamp    ${time_return}
    ${order_item_id_1}      set variable        ${list_order_item_id}[0]
    ${order_item_id_2}      set variable        ${list_order_item_id}[1]
    ${headers}    Create Dictionary     Authorization=${bearertoken}     Content-Type=application/json;charset=utf-8
    ${data}       set variable      { "shop_id": ${shop_id}, "order": { "reverse_order_lines": [ { "return_order_line_gmt_create": ${return_order_line_gmt_create}, "is_need_refund": true, "trade_order_gmt_create": ${timestamp}, "reason_text": "Sản phẩm không giống mô tả", "item_unit_price": 715000, "trade_order_line_id": ${order_item_id_1}, "return_order_line_gmt_modified": ${timestamp}, "ofc_status": "RETURN_RTM_TRANSIT_TO_SHIPPED", "seller_sku_id": "279634585_VNAMZ-436512132", "refund_payment_method": "VOYAGER_BANKTRANSFER", "reason_code": 30000215, "whqc_decision": "return_to_merchant", "reverse_status": "REFUND_PENDING", "refund_amount": 664600, "is_dispute": false, "reverse_order_line_id": 671715955924816 }, { "return_order_line_gmt_create": ${timestamp}, "is_need_refund": true, "trade_order_gmt_create": ${timestamp}, "reason_text": "Sản phẩm không giống mô tả", "item_unit_price": 319000, "trade_order_line_id": ${order_item_id_2}, "return_order_line_gmt_modified": 1649730970, "ofc_status": "RETURN_RTM_TRANSIT_TO_SHIPPED", "seller_sku_id": "279648335_VNAMZ-436518090", "refund_payment_method": "VOYAGER_BANKTRANSFER", "reason_code": 30000215, "whqc_decision": "return_to_merchant", "reverse_status": "REFUND_PENDING", "refund_amount": 3200, "is_dispute": false, "reverse_order_line_id": 671715956024816 } ], "request_type": "RETURN", "is_rtm": false, "shipping_type": "PICK_UP", "trade_order_id": ${order_id} } }
    Log    ${data}
    Create Session    lolo1    ${endpoint_lazada_pos_tool}   verify=True     max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    /mock/order/create-reverse-info   data=${data}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.text}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200
    ${reverse_order_id}         Get Value From Json       ${resp1.json()}          $..reverse_order_id
    ${reverse_order_id}         convert to string         ${reverse_order_id}[0]
    set test variable           ${reverse_order_id}       ${reverse_order_id}
    [Return]    ${reverse_order_id}

API update reverse info
    [Documentation]    phải gọi 'API create reverse info' trước
    [Arguments]    ${shop_id}     ${order_id}     ${reverse_order_id}     ${reverse_status}
    ${headers}    Create Dictionary     Authorization=${bearertoken}     Content-Type=application/json;charset=utf-8
    ${data}       set variable   { "shop_id": ${shop_id}, "reverse_order_id": "${reverse_order_id}", "reverse_status": "${reverse_status}" }
    Log    ${data}
    Create Session    lolo1    ${endpoint_lazada_pos_tool}   verify=True     max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    /mock/order/update-reverse-info   data=${data}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.text}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]    ${resp1}

Tạo đơn hàng trả hàng hoàn tiền
    [Arguments]    ${shop_id}     ${order_id}    ${reverse_status}
    ${reverse_order_id}           API create reverse info       ${shop_id}     ${order_id}
    API update reverse info       ${shop_id}     ${order_id}     ${reverse_order_id}     ${reverse_status}
    log to console                ${reverse_order_id}
    [Return]    ${reverse_order_id}

Click xác nhận đã nhận hàng trong DS Trả hàng hoàn tiền
    [Arguments]    ${reverse_order_id}
    ${headers}    Create Dictionary     Authorization=${bearertoken}     Content-Type=application/json;charset=utf-8        retail_object={"code":"${RETAILER_NAME}","id":${fb_pos_retailer_id},"branch_id":${BRANCH_ID},"user_id":20902,"user_name":"admin","zone_id":1}
    ${data}       set variable   {"action":"confirmDelivery"}
    Log    ${data}
    Create Session    lolo1    ${endpoint_kvpos_oders}      verify=True     max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    /returns/lazada/${reverse_order_id}/action   data=${data}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.text}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]    ${resp1}

Click tiến hành hoàn tiền trong DS Trả hàng hoàn tiền
    [Arguments]    ${reverse_order_id}
    ${headers}    Create Dictionary     Authorization=${bearertoken}     Content-Type=application/json;charset=utf-8        retail_object={"code":"${RETAILER_NAME}","id":${fb_pos_retailer_id},"branch_id":${BRANCH_ID},"user_id":20902,"user_name":"admin","zone_id":1}
    ${data}       set variable   {"action":"agreeRefund"}
    Log    ${data}
    Create Session    lolo1    ${endpoint_kvpos_oders}   verify=True     max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    /returns/lazada/${reverse_order_id}/action   data=${data}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.text}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]    ${resp1}

In phiếu giao lazada
    [Arguments]    ${shop_id}       ${order_id}
    ${order_item_id_1}      set variable        ${list_order_item_id}[0]
    ${order_item_id_2}      set variable        ${list_order_item_id}[1]
    ${headers}    Create Dictionary     Authorization=${bearertoken}     Content-Type=application/json;charset=utf-8        retail_object={"code":"${RETAILER_NAME}","id":${fb_pos_retailer_id},"branch_id":${BRANCH_ID},"user_id":20902,"user_name":"admin","zone_id":1}
    ${data}       set variable   {"orderId":"${order_id}","shopId":${shop_id},"orderItemIds":[${order_item_id_1},${order_item_id_2}]}
    Log    ${data}
    Create Session    lolo1    ${endpoint_kvpos_oders}      verify=True      max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    /orders/lazada-bills   data=${data}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.text}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]    ${resp1}

In phiếu giao hàng loạt cho đơn hàng lazada
    [Arguments]     @{ma_don_hang}
    @{encode_orderID}    create list
    FOR     ${i}    IN    @{ma_don_hang}
        ${resp}    Tìm đơn đặt hàng theo tab     ${i}      processed     order_process=1
        ${ship_id}    set variable      ${resp.json()['orders'][0]['_id']}
        append to list     ${encode_orderID}    ${ship_id}
    END
    Log    ${encode_orderID}
    ${ship_order_1}       set variable    ${encode_orderID}[0]
    ${ship_order_2}       set variable    ${encode_orderID}[1]
#    ${encode_orderID}    Convert List to String       ${encode_orderID}
#    ${encode_orderID}    remove string      ${encode_orderID}     ,
    ${data}     set variable    {"orderIds":["${ship_order_1}","${ship_order_2}"]}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    Create Session    lolo1    ${endpoint_kvpos_oders}    verify=True       max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    /orders/bulk-lazada-bills     data=${data}        headers=${headers}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200

Từ chối yêu cầu đổi trả đơn hàng lazada
    [Arguments]      ${reverse_order_id}
    ${headers}    Create Dictionary     Authorization=${bearertoken}     Content-Type=application/json;charset=utf-8        retail_object={"code":"${RETAILER_NAME}","id":${fb_pos_retailer_id},"branch_id":${BRANCH_ID},"user_id":20902,"user_name":"admin","zone_id":1}
    ${data}       set variable   {"action":"refuseRefund","comment":"refund","images":[{"url":"https://d1g7qs2bqguupl.cloudfront.net/autotmdt01/fbmsgimg-1a8530d3510f45c597c00fd0be386493.jpg","name":"IMG_1538.JPG"}],"reasonId":10000155}
    Log    ${data}
    Create Session    lolo1    ${endpoint_kvpos_oders}      verify=True      max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    /returns/lazada/${reverse_order_id}/action   data=${data}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.text}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]    ${resp1}

Click 'Từ chối' đổi trả đơn hàng lazada ở trạng thái bắt đầu đổi trả
    [Arguments]      ${reverse_order_id}
    ${headers}    Create Dictionary     Authorization=${bearertoken}     Content-Type=application/json;charset=utf-8        retail_object={"code":"${RETAILER_NAME}","id":${fb_pos_retailer_id},"branch_id":${BRANCH_ID},"user_id":20902,"user_name":"admin","zone_id":1}
    ${data}       set variable   {"action":"refuseReturn","comment":"refund","images":[{"url":"https://d1g7qs2bqguupl.cloudfront.net/autotmdt01/fbmsgimg-1a8530d3510f45c597c00fd0be386493.jpg","name":"IMG_1538.JPG"}],"reasonId":10000155}
    Log    ${data}
    Create Session    lolo1    ${endpoint_kvpos_oders}      verify=True      max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    /returns/lazada/${reverse_order_id}/action   data=${data}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.text}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]    ${resp1}

Click 'chỉ hoàn tiền' đơn hàng lazada
    [Arguments]      ${reverse_order_id}
    ${headers}    Create Dictionary     Authorization=${bearertoken}     Content-Type=application/json;charset=utf-8        retail_object={"code":"${RETAILER_NAME}","id":${fb_pos_retailer_id},"branch_id":${BRANCH_ID},"user_id":20902,"user_name":"admin","zone_id":1}
    ${data}       set variable   {"action":"instantRefund"}
    Log    ${data}
    Create Session    lolo1    ${endpoint_kvpos_oders}      verify=True      max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    /returns/lazada/${reverse_order_id}/action   data=${data}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.text}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]    ${resp1}

Đăng bán sản phẩm lên sàn Lazada với hàng không có phân loại
    [Arguments]     ${item_sku}     ${item_name}    ${description}    ${category_id}=4680   ${gia}=100000    ${ton}=1000    ${weight}=0.1    ${height}=10    ${length}=10   ${width}=10
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json    retailer=${RETAILER_NAME}    Accept=*/*
    ${data_create_oders}    Set Variable    {"kvProductId":0,"kvCategoryId":0,"itemSku":"${item_sku}","itemName":"${item_name}","description":"${description}","hasVariants":false,"weight":${weight},"originalPrice":${gia},"promotionPrice":0,"kvStock":${ton},"dimension":{"packageHeight":${height},"packageLength":${length},"packageWidth":${width}},"type":"COMPLETED","channelProducts":[{"Name":"${lazada_shop}","channelId":${channel_id},"channelType":1,"shopId":"${lazada_api_shop_id}","status":"STATUS","tierVariation":[],"categoryId":${category_id},"attributes":[{"attributeId":20000,"attributeValueList":[{"valueId":0,"attributeName":"brand","valueUnit":"","originalValueName":"No brand","attributeType":"normal"}]}],"image":{"imageIdList":["50a20b5b22a54c8814b9d14c3a9dbabf"],"imageUrlList":["https://vn-live-02.slatic.net/p/50a20b5b22a54c8814b9d14c3a9dbabf.png"]}}]}
    Log    ${data_create_oders}
    Create Session    lolo1    ${endpoint_kvpos_oders}   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /omni/product-posts   data=${data_create_oders}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.text}
    Log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200
    [Return]    ${resp}

Đăng bán sản phẩm lên sàn Lazada với hàng phân loại
    [Arguments]     ${item_sku}     ${item_name}    ${description}   ${list_option}   ${list_gia}    ${list_ton}     ${category_id}=4680     ${weight}=0.1    ${height}=10    ${length}=10   ${width}=10
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json    retailer=${RETAILER_NAME}    Accept=*/*
    ${count}            get length      ${list_gia}
    ${variant_model}    set variable    ${EMPTY}
    FOR    ${index}     IN RANGE     ${count}
        ${variant_model}    catenate    ${variant_model}{"tierIndex":[${index}],"promotionPrice":0,"originalPrice":${list_gia}[${index}],"normalStock":${list_ton}[${index}],"modelSku":"${item_sku}-${index}"},
    END
    ${variant_model}    Get Substring   ${variant_model}    0    -1
    ${option_list}      set variable    ${EMPTY}
    FOR    ${item}      IN           @{list_option}
        ${option_list}      catenate    ${option_list}{"image":{"imageId":"","imageUrl":""},"option":"${item}"},
    END
    ${option_list}      Get Substring   ${option_list}      0    -1

    ${data_create_oders}     set variable    {"kvProductId":0,"kvCategoryId":0,"itemSku":"","itemName":"${item_name}","description":"${description}","hasVariants":true,"weight":${weight},"originalPrice":0,"promotionPrice":0,"kvStock":0,"dimension":{"packageHeight":${height},"packageLength":${length},"packageWidth":${width}},"type":"COMPLETED","variantModel":[${variant_model}],"channelProducts":[{"Name":"${lazada_shop}","sizeChart":"","channelId":${channel_id},"channelType":1,"shopId":"${lazada_api_shop_id}","status":"STATUS","tierVariation":[{"name":"Đơnvịtính","optionList":[${option_list}]}],"categoryId":${category_id},"attributes":[{"attributeId":20000,"attributeValueList":[{"valueId":0,"attributeName":"brand","valueUnit":"","originalValueName":"No brand","attributeType":"normal"}]}],"image":{"imageIdList":["50a20b5b22a54c8814b9d14c3a9dbabf"],"imageUrlList":["https://vn-live-02.slatic.net/p/50a20b5b22a54c8814b9d14c3a9dbabf.png"]}}]}
    Log    ${data_create_oders}
    Create Session    lolo1    ${endpoint_kvpos_oders}   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo1    /omni/product-posts   data=${data_create_oders}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.text}
    Log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200
    [Return]    ${resp}