*** Settings ***
Resource          ../../Resources/Environment_Data/Env_Product/${env}.robot
Library           JSONLibrary
Library           RequestsLibrary
Library           String
Library           StringFormat
Library           BuiltIn
Library           ../../Common/Lib/authorize.py
Resource          api_dang_nhap.robot
Resource          api_man_hinh_tong_quan.robot
Resource          api_hang_hoa.robot
Resource          api_don_hang.robot
Resource          api_nha_cung_cap.robot
Resource          ../../Common/Lib/list_dictionary.robot

*** Variables ***

*** Keywords ***
Tạo đơn đặt hàng tiktok qua API
    [Arguments]     ${list_sku_san_pham}      ${input_tiktok}   ${payment_method}=CASH_ON_DELIVERY  ${order_status}=111     ${sub_total}=1   ${platform_discount}=0   ${shipping_fee_seller_discount}=0
    ${rand_str}     generate random string      10
    ${rand_num}     generate random string      8     [NUMBERS]
    ${ten_kh}       catenate        AUTO_NAME_${rand_str}
    ${dia_chi}      catenate        AUTO_ADDRESS_${rand_str}
    ${thanh_pho}    catenate        AUTO_CITY_${rand_str}
    ${khu_vuc}      catenate        AUTO_lOC_${rand_str}
    ${phuong_xa}    catenate        AUTO_ADDRESS2_${rand_str}
    ${dien_thoai}   catenate        03${rand_num}
    ${length}       get length      ${list_sku_san_pham}
    ${data_item}        Create List
    FOR     ${index}    IN RANGE    ${length}
            ${resp}     api get thông tin hàng hóa trên sàn tiktok      ${input_tiktok}    ${list_sku_san_pham}[${index}]
            ${product_name}     set variable    ${resp.json()['Data'][0]['ItemName']}
            ${get_item_id}     set variable     ${resp.json()['Data'][0]['ItemId']}
            ${get_parent_item_id}     set variable     ${resp.json()['Data'][0]['ParentItemId']}
            ${get_map_id}     set variable     ${resp.json()['Data'][0]['Id']}
            append to list    ${data_item}    {"product_id": "${get_parent_item_id}", "product_name": "${product_name}", "quantity": 1, "seller_sku": "", "sku_display_status": 111, "sku_ext_status": 0, "sku_id": "${get_item_id}", "sku_image": "https://p16-oec-va.ibyteimg.com/tos-maliva-i-o3syd03w52-us/27c0818bb43940e5b4a07f0e90486714~tplv-o3syd03w52-origin-jpeg.jpeg?", "sku_name": "${list_sku_san_pham[${index}]}", "sku_original_price": 10000, "sku_platform_discount": 0, "sku_sale_price": 10000, "sku_seller_discount": 0, "sku_type": 3}], "order_line_list": [ { "order_line_id": "576515151586167461", "sku_id": "${get_item_id}" }
    END
    log     ${data_item}
    ${data_item}    Convert List to String    ${data_item}
    ${data_str}     set variable     {"order_status": ${order_status}, "buyer_message": "", "buyer_uid": "7494476762061441701", "cancel_order_sla": 1653709017, "delivery_option": "STANDARD", "ext_status": 0, "fulfillment_type": 0, "item_list": [${data_item}],"package_list": [ { "package_id": "1152951557126326949" } ], "payment_info": { "currency": "VND", "original_shipping_fee": 0, "original_total_product_price": 100000, "platform_discount": ${platform_discount}, "seller_discount": 0, "shipping_fee": 0, "shipping_fee_platform_discount": 0, "shipping_fee_seller_discount": ${shipping_fee_seller_discount}, "sub_total": ${sub_total}, "taxes": 0, "total_amount": 100000 }, "payment_method": "${payment_method}", "receiver_address_updated": 0, "recipient_address": { "address_detail": "${dia_chi}", "address_line_list": [], "city": "${khu_vuc}", "district": "${phuong_xa}", "full_address": "${dia_chi}", "name": "${ten_kh}", "phone": "${dien_thoai}", "region": "VN", "region_code": "VN", "state": "${thanh_pho}", "town": "", "zipcode": "" }, "rts_sla": 1652672217, "shipping_provider": "TT Virtual JNT express", "shipping_provider_id": "6617675021119438849", "tracking_number": "111", "tts_sla": 1652845017 }
    log     ${data_str}
    ${get_tiktok_identitykey_id}         Get tiktok identitykey id thr API       ${input_tiktok}
    ${headers}     Create dictionary     kv-shop-id=${get_tiktok_identitykey_id}         Authorization=${bearertoken}    content-type=application/json;charset=UTF-8    verify=False
    create session      lolo     ${endpoint_tiktok_tool}      headers=${headers}    verify=False
    ${resp} =    post request    lolo    /mock/orders     data=${data_str}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings     ${resp.status_code}     200
    ${get_order_id}        Get data from response json     ${resp.json()}      $..order_id
    log to console      đã tạo đơn ${get_order_id}
    Return From Keyword    ${get_order_id}

get Channel Id sàn shopee
    [Arguments]    ${shop_name}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    Content-Type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}     verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${response}    get request    session1    /fp/omnichannel/retailer-channels?includeChannelInActive=1
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    should contain     ${response.text}     ${shop_name}
    ${channel_id}    get regexp matches     ${response.text}     .ChannelId.:(\\d+),"RetailerId":\\d+,"Name":"${shop_name}"    1
    log    ${channel_id}[0]
    [Return]    ${channel_id}[0]

Mapping hàng hóa 1 -1 sàn Tiktok
    [Arguments]    ${shop_name}     ${sku_hh_san}    ${ma_hh_kv}
    ${channel_id}    get Channel Id sàn shopee     ${shop_name}
    ${pr_kv_id}    Get ID hàng hóa KV theo mã hàng hóa       ${ma_hh_kv}
    # lấy thông tin hh sàn
    ${resp}    Lấy thông tin hàng hóa trên sàn shopee chưa có liên kết với KV     ${shopee_shop}     ${sku_hh_san}
    ${check}    run keyword and return status        log    ${resp.json()[0]['ParentItemId']}
    run keyword if    '${check}'=='False'    fail     Hàng hóa ${sku_hh_san} đã mapping với ${ma_hh_kv}
    ${parent_item_id}    set variable     ${resp.json()[0]['ParentItemId']}
    ${body}    set variable     {"ChannelId":${channel_id},"ProductKvId":${pr_kv_id},"OrderId":"","ProductChannelTrackKey":"${parent_item_id}","InvoiceId":""}
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    Content-Type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}     verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${response}    requestslibrary.post request     session1    /fp/omnichannel/mapping-kv-product    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    # check_kq
    ${resp}    Lấy thông tin hàng hóa KV có mapping với hàng hóa sàn      ${ma_hh_kv}
    should contain    ${resp.text}    "ProductChannelSku":"${sku_hh_san}"