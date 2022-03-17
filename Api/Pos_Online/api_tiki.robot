*** Settings ***
Resource          ../api_access.robot
Resource          ../api_shopee.robot
Library           DateTime
Library           StringFormat
Library           ../../Common/Lib/authorize.py
*** Variables ***
*** Keywords ***
Tạo đơn đặt hàng Tiki qua API POS OL
    [Arguments]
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
    ${data_str}    Set Variable    {"Order":{"code":"","relation_code":"","fulfillment_type":"cross_border","status":"queueing","is_rma":false,"is_vat_exporting":false,"has_backorder_items":true,"created_at":"2020-08-13 22:53:18","updated_at":"2020-08-15 11:10:02","invoice":{"items_count":0,"items_quantity":0,"subtotal":0,"grand_total":0,"collectible_amount":0,"discount_amount":0,"discount_tikixu":0,"discount_promotion":0,"discount_percent":0,"discount_coupon":0,"discount_other":0,"gift_card_amount":0,"gift_card_code":null,"coupon_code":null,"shipping_amount_after_discount":0,"shipping_discount_amount":0,"handling_fee":0,"other_fee":0,"total_seller_fee":-1,"total_seller_income":0,"purchased_at":"2020-08-13 22:53:18","tax_info":null},"tiki_warehouse":{"id":4,"name":"Sài Gòn","code":"sgn"},"customer":{"id":1921399,"full_name":"${ten_kh}"},"shipping":{"partner_id":"1","partner_name":"Tiki Team","tracking_code":null,"status":"New","plan":{"id":1,"name":"Giao hàng tiêu chuẩn","is_free_shipping":false,"promised_delivery_date":"2020-08-28 23:59:59","description":"Giao vào Thứ sáu, 28/08"},"address":{"full_name":"${ten_kh}","street":"${dia_chi}","ward":"${phuong_xa}","ward_tiki_code":"VN039013011","district":"${khu_vuc}","district_tiki_code":"VN039013","region":"${thanh_pho}","region_tiki_code":"VN039","country":"Việt Nam","country_id":"VN","email":"0908765135@gmail.com","phone":"${dien_thoai}"}},"payment":{"method":"cod","is_prepaid":false,"status":"success","description":"Thanh toán tiền mặt khi nhận hàng"},"delivery":{"delivery_confirmed":false,"delivery_confirmed_at":null,"delivery_confirmed_by_customer":false,"delivery_confirmed_by_customer_at":null,"delivery_note":null},"installment_info":null,"cancel_info":null,"rma_info":null,"items":[${data_item}],"status_histories":[]}}
    ${headers}    Create Dictionary    Content-Type=application/json
    Create Session    lolo    ${mockapi_tiki}       verify=True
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