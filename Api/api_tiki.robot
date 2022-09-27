*** Settings ***
Resource          api_access.robot
Resource          api_danhmuc_hanghoa.robot
Library           DateTime
Resource          ../Api/api_thietlap.robot

*** Variables ***
${mockapi_tiki}   https://kvpos.com:55023
${endpoint_product_tiki}    /omnichannel/getproductbychannelid?ChannelId={0}&BranchId={1}&channelType=3
${endpoint_tiki}      /tikis
${endpoint_mapping_tiki}      /omnichannel/addproductandmapping?kvuniqueparam=2020
${endpoint_delete_mapping}    /omnichannel/deleteProductMapping?kvuniqueparam=2020

*** Keywords ***
Lấy thông tin tồn kho của sp trên sàn Tiki
    [Arguments]    ${item_sku}
    ${resp1}    API GET thông tin hàng hóa trên sàn Tiki            ${tiki_shop}    ${item_sku}
    ${parent_item_id}    get value from json     ${resp1.json()}    $.Data..ParentItemId
    ${item_id}     get value from json     ${resp1.json()}     $.Data..ItemId
    ${response}     Get item information via tiki api      ${item_id}[0]
    log    ${response.json()['inventory']['warehouse_stocks'][0]['quantity_available']}
    ${ton_sp_san}    set variable     ${response.json()['inventory']['warehouse_stocks'][0]['quantity_available']}
    [Return]     ${ton_sp_san}

Get tiki channel id thr API
    [Arguments]     ${input_shop_tiki}
    ${jsonpath_id_tiki}    StringFormat.Format String    $..Data[?(@.Name=='{0}')].Id    ${input_shop_tiki}
    ${get_channel_tiki_id}    Get data from API    ${endpoint_tiki}    ${jsonpath_id_tiki}
    Return From Keyword    ${get_channel_tiki_id}

Get tiki identitykey id thr API
    [Arguments]     ${input_shop_tiki}
    ${get_resp}     Get Request and return body    ${endpoint_tiki}
    ${jsonpath_identityke_id}    Catenate    $..Data[?(@.Name=='${input_shop_tiki}')].IdentityKey
    ${get_identitykey_id}    Get data from response json     ${get_resp}   ${jsonpath_identityke_id}
    Return From Keyword      ${get_identitykey_id}

Get id and item id in Tiki by item sku thr API
    [Arguments]     ${input_shop_tiki}    ${input_ma_hh_tiki}
    ${get_channel_tiki_id}   Get tiki channel id thr API    ${input_shop_tiki}
    ${endpoint_product_tiki}      StringFormat.Format String     ${endpoint_product_tiki}    ${get_channel_tiki_id}   ${BRANCH_ID}
    ${get_resp}   Get Request and return body    ${endpoint_product_tiki}
    ${jsonpath_item_id}     StringFormat.Format String     $..Data[?(@.ItemSku=='{0}')].ItemId    ${input_ma_hh_tiki}
    ${get_item_id}      Get data from response json    ${get_resp}    $..Data[?(@.ItemSku=='${input_ma_hh_tiki}')].ItemId
    ${get_map_id}      Get data from response json    ${get_resp}    $..Data[?(@.ItemSku=='${input_ma_hh_tiki}')].Id
    Return From Keyword   ${get_item_id}      ${get_map_id}

Get item id in Tiki by product code thr API
    [Arguments]     ${input_shop_tiki}    ${input_product}
    ${resp}    api get thông tin hàng hóa trên sàn tiki      ${input_shop_tiki}    ${input_product}
    ${get_item_id}      Get Value From Json    ${resp.json()}    $..Data[?(@.ItemSku=='${input_product}')].ItemId
    ${get_item_id}     set variable if     ${get_item_id}     ${get_item_id}[0]     0
    run keyword if     '${get_item_id}'=='0'    Không tìm được item id bằng mã hh KV ${input_product}, Kiểm tra lại kết nối hàng hóa ${input_product}
    [Return]    ${get_item_id}

Get item id and sku kv in Tiki by product code thr API
    [Arguments]     ${input_shop_tiki}    ${input_product}
    ${resp}    api get thông tin hàng hóa trên sàn tiki      ${input_shop_tiki}    ${input_product}
    ${get_item_id}     Get Value From Json    ${resp.json()}    $..Data[?(@.ItemSku=='${input_product}')].ItemId
    ${get_item_id}     set variable if     ${get_item_id}     ${get_item_id}[0]     0
    ${get_sku_kv}      Get Value From Json    ${resp.json()}    $..Data[?(@.ItemSku=='${input_product}')].KvProductSku
    ${get_sku_kv}      set variable if     ${get_sku_kv}      ${get_sku_kv}[0]     0
    run keyword if     '${get_item_id}'=='0'    Không tìm được item id bằng mã hh KV ${input_product}, Kiểm tra lại kết nối hàng hóa ${input_product}
    [Return]    ${get_item_id}  ${get_sku_kv}

Get item id in Tiki by product SKU in tiki shop thr API
    [Arguments]     ${input_shop_tiki}    ${tiki_pr_sku}
    ${get_channel_tiki_id}   Get tiki channel id thr API    ${input_shop_tiki}
    ${endpoint_product_tiki}      StringFormat.Format String     ${endpoint_product_tiki}    ${get_channel_tiki_id}   ${BRANCH_ID}
    ${get_resp}   Get Request and return body    ${endpoint_product_tiki}
    ${jsonpath_item_id}   Set Variable    $..Data[?(@.ItemSku=='${tiki_pr_sku}')].ItemId
    ${get_item_id}      Get data from response json    ${get_resp}    ${jsonpath_item_id}
    Return From Keyword   ${get_item_id}

Get list item id by list product code in Tiki thr API
    [Arguments]     ${input_shop_tiki}    ${list_product}
    ${get_channel_tiki_id}   Get tiki channel id thr API    ${input_shop_tiki}
    ${endpoint_product_tiki}      StringFormat.Format String     ${endpoint_product_tiki}    ${get_channel_tiki_id}   ${BRANCH_ID}
    ${get_resp}   Get Request and return body    ${endpoint_product_tiki}
    ${list_item_id}     Create List
    FOR    ${item_pr}    IN ZIP    ${list_product}
         ${jsonpath_item_id}     StringFormat.Format String     $..Data[?(@.KvProductSku=='{0}')].ItemId    ${item_pr}
         ${get_item_id}      Get data from response json    ${get_resp}    ${jsonpath_item_id}
         Append To List      ${list_item_id}   ${get_item_id}
    END
    Log    ${list_item_id}
    Return From Keyword   ${list_item_id}

Tạo đơn đặt hàng sàn Tiki
    [Documentation]    sinh
    [Arguments]    ${input_shop_tiki}    ${list_sku_hh}    ${produc_name}     ${list_price}    ${list_so_luong_dat_hang}
    ...    ${list_discount}=0    ${list_discount_point}=0
    ${rand_str}       generate random string    10
    ${rand_num}       generate random string    8    [NUMBERS]
    ${ten_kh}       catenate    AUTO_NAME_${rand_str}
    ${dia_chi}      catenate    AUTO_ADDRESS_${rand_str}
    ${thanh_pho}    catenate    AUTO_CITY_${rand_str}
    ${khu_vuc}      catenate    AUTO_lOC_${rand_str}
    ${phuong_xa}    catenate    AUTO_ADDRESS2_${rand_str}
    ${dien_thoai}   catenate    03${rand_num}
    ${length}     Get Length    ${list_sku_hh}
    ${data_item}      Create List
    FOR    ${index}      IN RANGE    ${length}
        ${get_item_id}      ${get_map_id}    Get id and item id in Tiki by item sku thr API     ${input_shop_tiki}     ${list_sku_hh[${index}]}
        Append To List     ${data_item}    {"id": 1,"product": {"id": ${get_item_id},"type": "simple","super_id": 0,"master_id": ${get_item_id},"sku": " ${list_sku_hh[${index}]}","name": "${produc_name[${index}]}","catalog_group_name": null,"inventory_type": "backorder","imeis": [],"serial_numbers": [],"thumbnail": "https://salt.tikicdn.com/cache/280x280/ts/product/9d/df/0e/20272d014757fb8d94eabb8a630b088b.jpg","seller_product_code": "9780008141783","seller_supply_method": null},"invoice": {"price": ${list_price[${index}]},"quantity": ${list_so_luong_dat_hang[${index}]},"subtotal": 0,"row_total": 0,"discount_amount": ${list_discount[${index}]},"discount_tikixu": ${list_discount_point[${index}]},"discount_promotion": 0,"discount_percent": 2000,"discount_coupon": 0,"discount_other": 0,"discount_tikier": 0,"discount_tiki_first": 0,"is_seller_discount_coupon": false,"is_taxable": false,"fob_price": 0,"seller_fee": 0,"seller_income": 0},"seller": {"id": 14626,"name": "Experal"},"confirmation": {"status": "confirmed"},"inventory_requisition": {"id": 15030509,"code": "SGN/BOP/20/08/350345","seller_inventory_id": 13175,"status": "done","is_printed": false,"pickup_method": "cross_border","warehouse_code": "sgn","error": null,"created_at": "2020-08-14 08:42:33"},"inventory_withdrawals": []}
    END
    Log     ${data_item}
    ${data_item}    Convert List to String    ${data_item}
    Log    ${data_item}
    ${id_kh}     Get customer id and code by number phone thr API    ${dien_thoai}
    ${id_kh}    set variable     ${id_kh}[0]
    ${data_str}    Set Variable    {"Order":{"code":"","relation_code":"","fulfillment_type":"cross_border","status":"queueing","is_rma":false,"is_vat_exporting":false,"has_backorder_items":true,"created_at":"2020-08-13 22:53:18","updated_at":"2020-08-15 11:10:02","invoice":{"items_count":0,"items_quantity":0,"subtotal":0,"grand_total":0,"collectible_amount":0,"discount_amount":0,"discount_tikixu":0,"discount_promotion":0,"discount_percent":0,"discount_coupon":0,"discount_other":0,"gift_card_amount":0,"gift_card_code":null,"coupon_code":null,"shipping_amount_after_discount":0,"shipping_discount_amount":0,"handling_fee":0,"other_fee":0,"total_seller_fee":-1,"total_seller_income":0,"purchased_at":"2020-08-13 22:53:18","tax_info":null},"tiki_warehouse":{"id":4,"name":"Sài Gòn","code":"sgn"},"customer":{"id":${id_kh},"full_name":"${ten_kh}"},"shipping":{"partner_id":"1","partner_name":"Tiki Team","tracking_code":null,"status":"New","plan":{"id":1,"name":"Giao hàng tiêu chuẩn","is_free_shipping":false,"promised_delivery_date":"2020-08-28 23:59:59","description":"Giao vào Thứ sáu, 28/08"},"address":{"full_name":"${ten_kh}","street":"${dia_chi}","ward":"${phuong_xa}","ward_tiki_code":"VN039013011","district":"${khu_vuc}","district_tiki_code":"VN039013","region":"${thanh_pho}","region_tiki_code":"VN039","country":"Việt Nam","country_id":"VN","email":"0908765135@gmail.com","phone":"${dien_thoai}"}},"payment":{"method":"cod","is_prepaid":false,"status":"success","description":"Thanh toán tiền mặt khi nhận hàng"},"delivery":{"delivery_confirmed":false,"delivery_confirmed_at":null,"delivery_confirmed_by_customer":false,"delivery_confirmed_by_customer_at":null,"delivery_note":null},"installment_info":null,"cancel_info":null,"rma_info":null,"items":[${data_item}],"status_histories":[]}}
    ${headers}    Create Dictionary    Content-Type=application/json
    Create Session    lolo    ${mockapi_tiki}       verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo    tiki/create-order   data=${data_str}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200
    ${get_ma_dh_tiki}      Get data from response json     ${resp.json()}      $..code
    ${info}    create dictionary
    ...    item_id=${get_item_id}
    ...    ten_kh=${ten_kh}
    ...    dia_chi=${dia_chi}
    ...    thanh_pho=${thanh_pho}
    ...    khu_vuc=${khu_vuc}
    ...    phuong_xa=${phuong_xa}
    ...    dien_thoai=${dien_thoai}
    ...    ma_dh_tiki=${get_ma_dh_tiki}
    ...    item_id=${get_item_id}
    [Return]    ${info}

Create order Tiki thr API by Sku product of Tiki
    [Documentation]     keyword tạo đơn hàng bằng mã SKU sản phẩm trên sàn, có thể sử dụng sản phẩm đã liên kết với KV hoặc chưa có liên kết với KV
    [Arguments]    ${input_shop_tiki}  ${list_product_num}    ${produc_name}    ${list_price}     ${list_discount}       ${list_discount_point}   ${ten_kh}     ${dia_chi}     ${thanh_pho}    ${khu_vuc}      ${phuong_xa}      ${dien_thoai}
    ${list_product}   Get Dictionary Keys      ${list_product_num}
    ${list_num}   Get Dictionary Values      ${list_product_num}
    ${get_item_id}      ${get_map_id}   Get id and item id in Tiki by item sku thr API     ${input_shop_tiki}  ${list_product}[0]
    ${get_cur_date}     Get Current Date    result_format=%Y-%m-%d %H:%M:%S
    ${date}   Add Time To Date    ${get_cur_date}     1 hour    result_format=%Y-%m-%d %H:%M:%S
    ${length}     Get Length    ${list_product}
    ${dia_chi}    Set Variable If    '${dia_chi}'=='none'    ${EMPTY}   ${dia_chi}
    ${khu_vuc}    Set Variable If    '${khu_vuc}'=='none'    ${EMPTY}   ${khu_vuc}
    ${phuong_xa}    Set Variable If    '${phuong_xa}'=='none'    ${EMPTY}   ${phuong_xa}
    ${dien_thoai}    Set Variable If    '${dien_thoai}'=='none'    ${EMPTY}   ${dien_thoai}
    ${thanh_pho}    Set Variable If    '${thanh_pho}'=='none'    ${EMPTY}   ${thanh_pho}
    ${data_item}      Create List
    FOR    ${index}      IN RANGE    ${length}
         Append To List     ${data_item}    {"id": 1,"product": {"id": ${get_item_id},"type": "simple","super_id": 0,"master_id": ${get_item_id},"sku": " ${list_product[${index}]}","name": "${produc_name}","catalog_group_name": null,"inventory_type": "backorder","imeis": [],"serial_numbers": [],"thumbnail": "https://salt.tikicdn.com/cache/280x280/ts/product/9d/df/0e/20272d014757fb8d94eabb8a630b088b.jpg","seller_product_code": "9780008141783","seller_supply_method": null},"invoice": {"price": ${list_price[${index}]},"quantity": ${list_num[${index}]},"subtotal": 0,"row_total": 0,"discount_amount": ${list_discount[${index}]},"discount_tikixu": ${list_discount_point[${index}]},"discount_promotion": 0,"discount_percent": 2000,"discount_coupon": 0,"discount_other": 0,"discount_tikier": 0,"discount_tiki_first": 0,"is_seller_discount_coupon": false,"is_taxable": false,"fob_price": 0,"seller_fee": 0,"seller_income": 0},"seller": {"id": 14626,"name": "Experal"},"confirmation": {"status": "confirmed"},"inventory_requisition": {"id": 15030509,"code": "SGN/BOP/20/08/350345","seller_inventory_id": 13175,"status": "done","is_printed": false,"pickup_method": "cross_border","warehouse_code": "sgn","error": null,"created_at": "2020-08-14 08:42:33"},"inventory_withdrawals": []}
    END
    Log     ${data_item}
    ${data_item}    Convert List to String    ${data_item}
    Log    ${data_item}
    ${data_str}    Set Variable    {"Order":{"code":"","relation_code":"","fulfillment_type":"cross_border","status":"queueing","is_rma":false,"is_vat_exporting":false,"has_backorder_items":true,"created_at":"2020-08-13 22:53:18","updated_at":"2020-08-15 11:10:02","invoice":{"items_count":0,"items_quantity":0,"subtotal":0,"grand_total":0,"collectible_amount":0,"discount_amount":0,"discount_tikixu":0,"discount_promotion":0,"discount_percent":0,"discount_coupon":0,"discount_other":0,"gift_card_amount":0,"gift_card_code":null,"coupon_code":null,"shipping_amount_after_discount":0,"shipping_discount_amount":0,"handling_fee":0,"other_fee":0,"total_seller_fee":-1,"total_seller_income":0,"purchased_at":"2020-08-13 22:53:18","tax_info":null},"tiki_warehouse":{"id":4,"name":"Sài Gòn","code":"sgn"},"customer":{"id":1921399,"full_name":"${ten_kh}"},"shipping":{"partner_id":"1","partner_name":"Tiki Team","tracking_code":null,"status":"New","plan":{"id":1,"name":"Giao hàng tiêu chuẩn","is_free_shipping":false,"promised_delivery_date":"2020-08-28 23:59:59","description":"Giao vào Thứ sáu, 28/08"},"address":{"full_name":"${ten_kh}","street":"${dia_chi}","ward":"${phuong_xa}","ward_tiki_code":"VN039013011","district":"${khu_vuc}","district_tiki_code":"VN039013","region":"${thanh_pho}","region_tiki_code":"VN039","country":"Việt Nam","country_id":"VN","email":"0908765135@gmail.com","phone":"${dien_thoai}"}},"payment":{"method":"cod","is_prepaid":false,"status":"success","description":"Thanh toán tiền mặt khi nhận hàng"},"delivery":{"delivery_confirmed":false,"delivery_confirmed_at":null,"delivery_confirmed_by_customer":false,"delivery_confirmed_by_customer_at":null,"delivery_note":null},"installment_info":null,"cancel_info":null,"rma_info":null,"items":[${data_item}],"status_histories":[]}}
    ${headers}    Create Dictionary    Content-Type=application/json
    Create Session    lolo    ${mockapi_tiki}       verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo    tiki/create-order   data=${data_str}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200
    ${get_ma_dh_tiki}      Get data from response json     ${resp.json()}      $..code
    Return From Keyword    ${get_ma_dh_tiki}

Create order Tiki thr API
    [Documentation]     keyword này để tạo đơn thành công cần sử dụng hàng hoá KV đã liên kết với sản phẩm trên sàn
    [Arguments]    ${input_shop_tiki}  ${list_product_num}    ${produc_name}    ${list_price}     ${list_discount}       ${list_discount_point}   ${ten_kh}     ${dia_chi}     ${thanh_pho}    ${khu_vuc}      ${phuong_xa}      ${dien_thoai}
    ${list_product}   Get Dictionary Keys      ${list_product_num}
    ${list_num}   Get Dictionary Values      ${list_product_num}
    ${list_item_id}   Get list item id by list product code in Tiki thr API     ${input_shop_tiki}  ${list_product}
    ${get_cur_date}     Get Current Date    result_format=%Y-%m-%d %H:%M:%S
    ${date}   Add Time To Date    ${get_cur_date}     1 hour    result_format=%Y-%m-%d %H:%M:%S
    ${length}     Get Length    ${list_item_id}
    ${dia_chi}    Set Variable If    '${dia_chi}'=='none'    ${EMPTY}   ${dia_chi}
    ${khu_vuc}    Set Variable If    '${khu_vuc}'=='none'    ${EMPTY}   ${khu_vuc}
    ${phuong_xa}    Set Variable If    '${phuong_xa}'=='none'    ${EMPTY}   ${phuong_xa}
    ${dien_thoai}    Set Variable If    '${dien_thoai}'=='none'    ${EMPTY}   ${dien_thoai}
    ${thanh_pho}    Set Variable If    '${thanh_pho}'=='none'    ${EMPTY}   ${thanh_pho}
    ${data_item}      Create List
    FOR    ${index}      IN RANGE    ${length}
         Append To List     ${data_item}    {"id": 1,"product": {"id": ${list_item_id[${index}]},"type": "simple","super_id": 0,"master_id": ${list_item_id[${index}]},"sku": " ${list_product[${index}]}","name": "${produc_name}","catalog_group_name": null,"inventory_type": "backorder","imeis": [],"serial_numbers": [],"thumbnail": "https://salt.tikicdn.com/cache/280x280/ts/product/9d/df/0e/20272d014757fb8d94eabb8a630b088b.jpg","seller_product_code": "9780008141783","seller_supply_method": null},"invoice": {"price": ${list_price[${index}]},"quantity": ${list_num[${index}]},"subtotal": 0,"row_total": 0,"discount_amount": ${list_discount[${index}]},"discount_tikixu": ${list_discount_point[${index}]},"discount_promotion": 0,"discount_percent": 2000,"discount_coupon": 0,"discount_other": 0,"discount_tikier": 0,"discount_tiki_first": 0,"is_seller_discount_coupon": false,"is_taxable": false,"fob_price": 0,"seller_fee": 0,"seller_income": 0},"seller": {"id": 14626,"name": "Experal"},"confirmation": {"status": "confirmed"},"inventory_requisition": {"id": 15030509,"code": "SGN/BOP/20/08/350345","seller_inventory_id": 13175,"status": "done","is_printed": false,"pickup_method": "cross_border","warehouse_code": "sgn","error": null,"created_at": "2020-08-14 08:42:33"},"inventory_withdrawals": []}
    END
    Log     ${data_item}
    ${data_item}    Convert List to String    ${data_item}
    Log    ${data_item}
    ${data_str}    Set Variable    {"Order":{"code":"","relation_code":"","fulfillment_type":"cross_border","status":"queueing","is_rma":false,"is_vat_exporting":false,"has_backorder_items":true,"created_at":"2020-08-13 22:53:18","updated_at":"2020-08-15 11:10:02","invoice":{"items_count":0,"items_quantity":0,"subtotal":0,"grand_total":0,"collectible_amount":0,"discount_amount":0,"discount_tikixu":0,"discount_promotion":0,"discount_percent":0,"discount_coupon":0,"discount_other":0,"gift_card_amount":0,"gift_card_code":null,"coupon_code":null,"shipping_amount_after_discount":0,"shipping_discount_amount":0,"handling_fee":0,"other_fee":0,"total_seller_fee":-1,"total_seller_income":0,"purchased_at":"2020-08-13 22:53:18","tax_info":null},"tiki_warehouse":{"id":4,"name":"Sài Gòn","code":"sgn"},"customer":{"id":1921399,"full_name":"${ten_kh}"},"shipping":{"partner_id":"1","partner_name":"Tiki Team","tracking_code":null,"status":"New","plan":{"id":1,"name":"Giao hàng tiêu chuẩn","is_free_shipping":false,"promised_delivery_date":"2020-08-28 23:59:59","description":"Giao vào Thứ sáu, 28/08"},"address":{"full_name":"${ten_kh}","street":"${dia_chi}","ward":"${phuong_xa}","ward_tiki_code":"VN039013011","district":"${khu_vuc}","district_tiki_code":"VN039013","region":"${thanh_pho}","region_tiki_code":"VN039","country":"Việt Nam","country_id":"VN","email":"0908765135@gmail.com","phone":"${dien_thoai}"}},"payment":{"method":"cod","is_prepaid":false,"status":"success","description":"Thanh toán tiền mặt khi nhận hàng"},"delivery":{"delivery_confirmed":false,"delivery_confirmed_at":null,"delivery_confirmed_by_customer":false,"delivery_confirmed_by_customer_at":null,"delivery_note":null},"installment_info":null,"cancel_info":null,"rma_info":null,"items":[${data_item}],"status_histories":[]}}
    ${headers}    Create Dictionary    Content-Type=application/json
    Create Session    lolo    ${mockapi_tiki}       verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo    tiki/create-order   data=${data_str}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200
    ${get_ma_dh_tiki}      Get data from response json     ${resp.json()}      $..code
    Return From Keyword    ${get_ma_dh_tiki}

Update status delivery in Tiki order
    [Arguments]   ${get_ma_dh_tiki}      ${input_trang_thai_giao}
    ${data_str}    Set Variable  {"status":"${input_trang_thai_giao}"}
    Log    ${data_str}
    ${headers}    Create Dictionary    Content-Type=application/json
    Create Session    lolo    ${mockapi_tiki}       verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Put Request    lolo    /tiki/v2/orders/${get_ma_dh_tiki}    data=${data_str}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200

Mapping product with tiki thr API
    [Arguments]   ${input_shop_tiki}    ${input_ma_hh_tiki}   ${input_product}
    ${API_URL}    set variable if     '${env}'=='autotmdt01_59923'    ${CHANNEL_API}     ${API_URL}
    ${get_item_id}  ${get_map_id}   Get id and item id in Tiki by item sku thr API        ${input_shop_tiki}    ${input_ma_hh_tiki}
    ${get_channel_id}   Get tiki channel id thr API      ${input_shop_tiki}
    ${get_product_id}   Get product id thr API    ${input_product}
    ${get_retailer_id}    Get RetailerID
    ${data_str}    Set Variable     {"ChannelProduct":{"BasePrice":0,"Price":0,"OnHand":0,"OnOrder":0,"Reserved":0,"EditChannelUrl":"https://sellercenter.tiki.vn/#/products/${get_item_id}","Id":"${get_map_id}","ItemId":${get_item_id},"ItemName":"Bộ Búp Bê Thời Trang Sariel 7721-7","ItemSku":"${input_ma_hh_tiki}","ParentItemId":2783283,"ChannelType":3,"Type":1,"RetailerId":${get_retailer_id},"RetailerCode":"${RETAILER_NAME}","BranchId":${BRANCH_ID},"ChannelId":${get_channel_id},"IsConnected":false,"CreatedDate":"","KvProductId":${get_product_id},"KvProductSku":"${input_product}","ErrorMessage":"","Status":"inactive","isSearch":true,"productSearchParam":"${input_product}","KvProductFullName":"chuột quang xám"}}
    Log    ${data_str}
    ${headers}=    Create Dictionary    Authorization=${bearertoken}    Content-Type=application/json;      Retailer=${RETAILER_NAME}    Branchid=${BRANCH_ID}
    Create Session    lolo    ${API_URL}    cookies=${resp.cookies}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo    ${endpoint_mapping_tiki}   data=${data_str}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200

Delete product mapping Tiki thr API
    [Arguments]     ${input_shop_tiki}     ${input_product}
    ${get_item_id}  ${sku_kv}    Get item id and sku kv in Tiki by product code thr API      ${input_shop_tiki}    ${input_product}
    ${get_channel_id}   Get tiki channel id thr API      ${input_shop_tiki}
    ${get_product_id}   Get product id thr API    ${sku_kv}
    ${data_str}    Set Variable     {"ChannelId":${get_channel_id},"KvProductId":${get_product_id},"ChannelProductId":${get_item_id}}
    Log    ${data_str}
    ${headers}=    Create Dictionary    Authorization=${bearertoken}    Content-Type=application/json;      Retailer=${RETAILER_NAME}    Branchid=${BRANCH_ID}
    Create Session    lolo    ${API_URL}    cookies=${resp.cookies}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo    ${endpoint_delete_mapping}   data=${data_str}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200

Delete tiki integration thr API
    [Arguments]   ${input_tiki}
    ${get_channel_id}      Get tiki channel id thr API       ${input_tiki}
    Create Session    lolo    ${API_URL}    cookies=${resp.cookies}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Delete Request    lolo    /tiki/${get_channel_id}?kvuniqueparam=2020
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200

Get item sku tiki by kv product sku
    [Arguments]     ${input_tiki}    ${input_ma_hh}
    ${get_channel_id}       Get tiki channel id thr API    ${input_tiki}
    ${endpoint_product_tiki}      StringFormat.Format String     ${endpoint_product_tiki}    ${get_channel_id}   ${BRANCH_ID}
    ${get_resp}   Get Request and return body    ${endpoint_product_tiki}
    ${get_item_sku}      Get data from response json    ${get_resp}    $..Data[?(@.KvProductSku=='${input_ma_hh}')].ItemSku
    Return From Keyword       ${get_item_sku}

Assert get item id in Tiki by kv product code succeed
    [Arguments]     ${input_shop_tiki}     ${input_product}
    ${get_item_id}   Get item id in Tiki by product code thr API    ${input_shop_tiki}     ${input_product}
    Should Not Be Equal As Strings    ${get_item_id}    0
    Return From Keyword    ${get_item_id}

Delete product mapping Tiki if mapping is visible thr API
    [Arguments]     ${input_shop_tiki}     ${input_product}
    ${get_item_sku}   Get item sku tiki by kv product sku      ${input_shop_tiki}     ${input_product}
    Run Keyword If    '${get_item_sku}'!='0'    Delete product mapping Tiki thr API    ${input_shop_tiki}     ${input_product}

Create list audit trail for map product Tiki
    [Arguments]     ${shop_tiki}      ${ma_hh}      ${ma_hh_tiki}
    ${get_item_id}      Wait Until Keyword Succeeds    10x    5s   Assert get item id in Tiki by kv product code succeed    ${shop_tiki}  ${ma_hh}
    ${list_audit}     Create List   Thêm mới liên kết hàng hóa: <br/>Tiki shop: ${shop_tiki} <br/>- <a href='#/Products?code=${ma_hh}' target='_blank'>${ma_hh}</a> liên kết với <a href='https://sellercenter.tiki.vn/#/products/${get_item_id}' target='_blank'>${get_item_id}</a> - ${ma_hh_tiki}<br/>
    Log    ${list_audit}
    Return From Keyword    ${list_audit}

Computaton total order Tiki
    [Arguments]     ${list_nums}    ${list_price}   ${list_discount}   ${list_discount_point}
    ${list_gg_sp}   Create List
    FOR    ${item_num}   ${item_gg}    ${item_point}    IN ZIP      ${list_nums}    ${list_discount}   ${list_discount_point}
         ${item_gg_sp}     Minus       ${item_gg}      ${item_point}
         ${item_gg_sp}     Devision    ${item_gg_sp}   ${item_num}
         ${item_gg_sp}     Evaluate    round(${item_gg_sp},0)
         Append To List    ${list_gg_sp}   ${item_gg_sp}
    END
    ${list_result_thanhtien}    Create List
    FOR    ${item_num}     ${item_price}   ${item_gg_sp}     IN ZIP      ${list_nums}    ${list_price}     ${list_gg_sp}
         ${result_giamoi}    Minus     ${item_price}   ${item_gg_sp}
         ${result_thanhtien}    Multiplication and round    ${result_giamoi}    ${item_num}
         Append To List    ${list_result_thanhtien}    ${result_thanhtien}
    END
    Log    ${list_result_thanhtien}
    ${result_tongtienhang}    Sum values in list    ${list_result_thanhtien}
    Return From Keyword   ${result_tongtienhang}

Check status order and status delivery Tiki
    [Arguments]     ${list_trangthai_tiki}
    ${get_length}   Get Length    ${list_trangthai_tiki}
    ${end_status}     Minus     ${get_length}   1
    ${end_status}   Replace floating point    ${end_status}
    ${input_trangthai_tiki}   Set Variable    ${list_trangthai_tiki[${end_status}]}
    ${result_trangthai_hoadon}      Run Keyword If      '${input_trangthai_tiki}'=='processing' or '${input_trangthai_tiki}'=='queueing'     Set Variable    Phiếu tạm    ELSE IF     '${input_trangthai_tiki}'=='canceled'     Set Variable    Đã hủy      ELSE      Set Variable    Đang xử lý
    ${result_trangthai_vandon}      Run Keyword If      '${input_trangthai_tiki}'=='picking'    Set Variable    Đang lấy hàng   ELSE IF      '${input_trangthai_tiki}'=='packaging' or '${input_trangthai_tiki}'=='finished_packing' or '${input_trangthai_tiki}'=='ready_to_ship'    Set Variable    Đã lấy hàng    ELSE IF     '${input_trangthai_tiki}'=='shipping' or '${input_trangthai_tiki}'=='handover_to_partner'    Set Variable   Đang giao hàng    ELSE IF   '${input_trangthai_tiki}'=='successful_delivery' or '${input_trangthai_tiki}'=='complete'     Set Variable   Giao thành công      ELSE IF       '${input_trangthai_tiki}'=='canceled'    Set Variable    Đã hủy    ELSE    Set Variable    Đang chuyển hoán
    ${result_status_vandon}      Run Keyword If      '${result_trangthai_vandon}'=='Đang lấy hàng'    Set Variable    7   ELSE IF      '${result_trangthai_vandon}'=='Đã lấy hàng'    Set Variable   9   ELSE IF     '${result_trangthai_vandon}'=='Đang giao hàng'    Set Variable   2    ELSE IF   '${result_trangthai_vandon}'=='Giao thành công'     Set Variable   3      ELSE    Set Variable    4
    Return From Keyword    ${result_trangthai_hoadon}       ${result_trangthai_vandon}      ${result_status_vandon}

Get item information via tiki api
    [Arguments]      ${item_id}
    ${path}          catenate    /integration/v2.1/products/${item_id}?includes=inventory
    Create Session    API    ${tiki_api_endpoint}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${headers}   create dictionary
    ...     Authorization=Bearer ${tiki_bearer_token}
    ...     User-Agent=kiotviet
    ${response}=     get request    API   ${path}   headers=${headers}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

API Mapping hàng hóa tại tab liên kết kênh bán Tiki
    [Arguments]     ${ma_hh_KV}    ${item_sku_tiki}
    ${API_URL}    set variable if     '${env}'=='autotmdt01_59923'    ${CHANNEL_API}     ${API_URL}
    ${get_item_id}    ${get_map_id}    Get id and item id in Tiki by item sku thr API    ${tiki_shop}    ${item_sku_tiki}
    ${tiki_pr_inf}    Get item information via tiki api    ${get_item_id}
    ${tiki_pr_name}    get value from json     ${tiki_pr_inf.json()}    $.name
    ${tiki_pr_master_id}    get value from json     ${tiki_pr_inf.json()}    $.master_id
    ${tiki_pr_name}    set variable     ${tiki_pr_name}[0]
    ${ProductKvId}    Get product ID     ${ma_hh_KV}
    ${product_inf}    get product name and price frm api    ${ma_hh_KV}
    ${retailerID}    get retailerid
    ${get_channel_tiki_id}   Get tiki channel id thr API    ${tiki_shop}
    ${body}    set variable    {"ProductMapping":{"Id":"${get_map_id}","ProductKvId":${ProductKvId},"ProductKvSku":"${ma_hh_KV}","ProductKvFullName":"${product_inf}[0]","RetailerId":${retailerID},"RetailerCode":"${RETAILER_NAME}","ProductChannelId":"${get_item_id}","ParentProductChannelId":"${tiki_pr_master_id}","ProductChannelSku":"${item_sku_tiki}","ChannelId":${get_channel_tiki_id},"ProductChannelName":"${tiki_pr_name}","ProductChannelType":1}}
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${RETAILER_NAME}    Authorization=${bearertoken}    content-type=application/json; charset=utf-8
    Create Session    session1    ${API_URL}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    post request    session1    /omnichannel/addproductmapping    data=${body}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    should contain     ${response.text}     "ProductKvSku":"${ma_hh_KV}"

Xóa mapping HH Tiki bằng sản phẩm trên sàn
    [Documentation]     CHÚ Ý SAU kyeword này sẽ tắt tự động mapping hh, vì không tắt mapping hh không xóa được mapping hh nếu trừng SKU
    [Arguments]     ${input_shop_tiki}     ${tiki_pr_sku}
    ${API_URL}    set variable if     '${env}'=='autotmdt01_59923'    ${CHANNEL_API}     ${API_URL}
    Lấy thông tin cấu hình thiết lập                                tiki
    Tùy chỉnh đồng bộ mapping hàng hóa                              tiki              auto_mapping_product=${False}
    ${get_item_id}      Get item id in Tiki by product SKU in tiki shop thr API      ${input_shop_tiki}    ${tiki_pr_sku}
    ${get_channel_id}   Get tiki channel id thr API      ${input_shop_tiki}
    ${resp}    API GET thông tin hàng hóa trên sàn Tiki    ${input_shop_tiki}    ${tiki_pr_sku}
    ${get_product_kv_id}    get value from json     ${resp.json()}    $.Data..KvProductId
    ${data_str}    Set Variable     {"ChannelId":${get_channel_id},"KvProductId":${get_product_kv_id}[0],"ChannelProductId":${get_item_id}}
    Log    ${data_str}
    ${headers}=    Create Dictionary    Authorization=${bearertoken}    Content-Type=application/json;    retailer=${RETAILER_NAME}   branchid=${BRANCH_ID}
    Create Session    lolo    ${API_URL}    cookies=${resp.cookies}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo     /omnichannel/deleteProductMapping?kvuniqueparam=2020   data=${data_str}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200

API GET thông tin hàng hóa trên sàn Tiki
    [Documentation]     ${channel_id} lấy tại suite setup qua keyword Login qua API
    [Arguments]     ${input_shop_tiki}     ${tiki_pr_sku}
    ${API_URL}    set variable if     '${env}'=='autotmdt01_59923'    ${CHANNEL_API}     ${API_URL}
    ${headers}=    Create Dictionary    Authorization=${bearertoken}    Content-Type=application/json;   retailer=${RETAILER_NAME}   branchid=${BRANCH_ID}
    Create Session    lolo    ${API_URL}    cookies=${resp.cookies}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${endpoint_get_inf}    set variable     /omnichannel/getproductbychannelid?ChannelId=${channel_id}&BranchId=${BRANCH_ID}&channelType=3&%24top=20&%24skip=0&ItemSku=${tiki_pr_sku}
    ${resp}=    get Request    lolo     ${endpoint_get_inf}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200
    should contain     ${resp.text}    ${tiki_pr_sku}
    [Return]      ${resp}

API Mapping hàng hóa trên sàn với sản phẩm KV sàn Tiki
    [Documentation]     Mapping hàng hóa trên popup danh sách hàng liên kết
    [Arguments]     ${ma_Sku_sp_san}      ${ma_hh_KV}
    ${API_URL}    set variable if     '${env}'=='autotmdt01_59923'    ${CHANNEL_API}     ${API_URL}
    ${ChannelId}     get tiki channel id thr api     ${tiki_shop}
    ${get_item_id}    ${get_map_id}    Get id and item id in Tiki by item sku thr API      ${tiki_shop}    ${ma_Sku_sp_san}
    run keyword if     '${get_item_id}'=='0'    FAIL     check lại ${ma_Sku_sp_san}, có thể mã kiểm tra không tồn tại
    ${response}    API GET thông tin hàng hóa trên sàn Tiki      ${tiki_shop}    ${ma_Sku_sp_san}
    ${ten_sp_tren_san}    get value from json      ${response.json()}    $.Data..ItemName
    ${ItemId}    get value from json      ${response.json()}    $.Data..ItemId
    ${ten_sp_tren_san}    set variable     ${ten_sp_tren_san}[0]
    ${ItemId}    set variable if     ${ItemId}      ${ItemId}[0]     0
    run keyword if       '${ItemId}'=='0'    Fail    Hàng hóa trên sàn có '${ma_Sku_sp_san}' không tồn tại
    ${retailerID}    get retailerid
    ${kv_pr_id}    get product id     ${ma_hh_KV}
    ${ten_hh_kv}    ${none}    get product name and price frm api     ${ma_hh_KV}
    ${body}    catenate    {"ChannelProduct":{"BasePrice":0,"Price":0,"OnHand":0,"OnOrder":0,"Reserved":0,"EditChannelUrl":"https://sellercenter.lazada.vn/product/publish/edit/${get_item_id}","Id":"${get_map_id}","ItemId":"${get_item_id}","ItemName":"${ten_sp_tren_san}","ItemSku":"${ma_Sku_sp_san}","ItemImages":[],"ParentItemId":"${get_item_id}","ChannelType":1,"Type":1,"RetailerId":${retailerID},"RetailerCode":"${RETAILER_NAME}","BranchId":${branch_id},"ChannelId":${ChannelId},"IsConnected":false,"KvProductId":${kv_pr_id},"KvProductSku":"${ma_hh_KV}","ErrorMessage":"","Status":"active","isSearch":true,"productSearchParam":"${ma_hh_KV}","KvProductFullName":"${ten_hh_kv}"}}
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${RETAILER_NAME}    Authorization=${bearertoken}    content-type=application/json; charset=utf-8
    Create Session    session1    ${API_URL}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    post request    session1    /omnichannel/addproductandmapping?kvuniqueparam=2020    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    should be equal as strings     ${response.text}    true

