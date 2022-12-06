*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../Api/api_lazada.robot
Resource           ../../../../Api/Pos_Online/api_pos.robot
Resource           ../../../../Api/Pos_Online/api_lazada.robot
Resource          ../../../../Api/Pos_Online/api_thiet_lap_hang_hoa_lazada.robot
Resource          ../../../../Web/KiotViet/dang_nhap.robot
Resource          ../../../../Api/api_hanghoa.robot

*** Variables ***
${button_setting}             //a[@href='#/setting']
${button_setting_channel}     //div[.='DauTshop']/parent::td/following-sibling::td//span[@title="Liên kết hàng hóa]
${button_on_auto mapping}     (//span[@class='toggle'])[4]
${popup_warning}              //h3[text()='Lưu ý khi tự động liên kết hàng hóa']
${button_xacnhan}             //button[text()='Xác nhận ']
${button_Save}                //a[@class='btn btn-lg btn-primary btn-icon-left']
${message_saochep_error}      //div[@aria-label='Hệ thống chỉ hỗ trợ tự động tạo và liên kết hàng hóa đối với hàng chưa liên kết']
${popup_quang_cao_FB}         //div[text()='Nhấn để mở danh sách hội thoại từ Facebook fanpage']
${button_close_FB}            //a[text()='Đóng']

*** Keywords ***
 # Đi đến màn hình liên kết hàng hóa theo channel
    #[Arguments]    ${URL}    ${user_name}     ${password}
    #Đăng nhập quản lý trên Kiotviet                 ${URL}    ${user_name}    ${password}
    #go to                                           https://annt22.kiotonline.shop:9921/posonline/#/setting/connection/list
    #Tắt quảng cáo FB
    #Wait Element And Click                          ${button_setting_channel}
#Tắt quảng cáo FB
    #wait until element is visible                 ${popup_quang_cao_FB}
    #wait element and click                        ${button_close_FB}

Lấy thông tin hàng hóa cùng ParentItemId
    [Documentation]     cùng có chung ParentItemId
    [Arguments]    ${ParentItemId}
    ${resp1}    Lấy thông tin hàng hóa trên danh sách liên kết     20
    ${sku_list}    get value from json    ${resp1.json()}    $..Data[?(@.ParentItemId==${parent_item_id})].ItemSku
    ${itemID_list}    get value from json    ${resp1.json()}    $..Data[?(@.ParentItemId==${parent_item_id})].ItemId
    ${itemName_list}    get value from json    ${resp1.json()}    $..Data[?(@.ParentItemId==${parent_item_id})].ItemName
    ${lenght}    get length     ${itemID_list}
    FOR    ${i}    IN RANGE    ${lenght}
        set test variable     ${sku_hh_${i}}            ${sku_list[${i}]}
        set test variable     ${ten_hh_san_${i}}        ${itemName_list[${i}]}
        set test variable     ${item_id_${i}}           ${itemID_list[${i}]}
    END

Lấy thông tin hàng hóa theo ItemId
   [Arguments]       ${channel_id}     ${ItemId}
    ${resp1}    Lấy thông tin hàng hóa trên danh sách liên kết     20         ${channel_id}
    ${Item_id}    get value from json    ${resp1.json()}    $..Data[?(@.ItemId==${ItemId})]
    Log     ${ItemId}

Xóa tất cả hàng hóa đã sao chép trên 1 shop
    [Arguments]    ${ten_shop}
    ${channel_id}    get lazada channel id thr api   ${ten_shop}
    Lấy thông tin cấu hình thiết lập            lazada      ${channel_id}
    Tùy chỉnh đồng bộ mapping hàng hóa          lazada    False
    ${tt_hh}    Lấy thông tin hàng hóa trên danh sách liên kết     50     ${channel_id}
    ${list_item_id}     get value from json   ${tt_hh.json()}     $.Data..ItemId
    ${list_item_sku}     get value from json   ${tt_hh.json()}     $.Data..KvProductSku
    log    ${list_item_sku}
    log     ${list_item_id}
    ${length}    get length     ${list_item_id}
    FOR    ${i}    IN RANGE     ${length}
        run keyword and ignore error    delete product thr api         ${list_item_sku}[${i}]
    END

Kiểm tra hàng hóa sau khi sao chép
    [Arguments]  ${ten_shop}
    ${channel_id}    get lazada channel id thr api   ${ten_shop}
    ${tt_hh}   Lấy thông tin hàng hóa trên danh sách liên kết     50     ${channel_id}
    Log     ${tt_hh}
    ${List_ten_sp_lazada}     get value from json    ${tt_hh.json()}     $.Data..ItemName
    ${List_ten_hh_kv}         get value from json    ${tt_hh.json()}     $.Data..KvProductName
    ${List_sku_hh_lazada}     get value from json    ${tt_hh.json()}     $.Data..ItemSku
    ${list_mahh_kv}           get value from json    ${tt_hh.json()}     $.Data..KvProductSku
    ${length}    get length     ${List_ten_sp_lazada}
    FOR    ${i}    IN RANGE    ${length}
      should be equal as strings    ${List_ten_sp_lazada[${i}]}      ${List_ten_hh_kv[${i}]}
    END
    ${length}    get length      ${List_sku_hh_lazada}
    FOR    ${i}    IN RANGE      ${length}
     should be equal as strings    ${List_sku_hh_lazada[${i}]}      ${list_mahh_kv[${i}]}
    END

Kiểm tra mapping hàng hóa trước khi sao chép
    [Arguments]    ${shop_name}   ${sku_sp_lazada}
        ${res}    API GET thông tin hàng hóa trên sàn Lazada          ${shop_name}       ${sku_sp_lazada}
        Log    ${res}
      ${check}    run keyword and return status      should contain               ${res.text}         "KvProductSku":""
        run keyword if    '${check}'=='True'     run keyword    Sao chép hàng hóa trên sàn theo ItemId

Kiểm tra sau khi sao chép hàng đã có lk
  [Arguments]     ${ten_shop}     ${ten_hang_hoa}
    ${channel_id}    get lazada channel id thr api   ${ten_shop}
    ${tt_hh}    Lấy thông tin hàng hóa đã sao chép tại danh mục hàng hóa      ${ten_hang_hoa}
    Log      ${tt_hh}
     ${check}    run keyword and return status      should contain               ${${tt_hh}.text}         'Code': '2111442275-1670292850259-1'
      run keyword if    '${check}'=='False'     fail     Sao chép hàng hóa thất bại do sp trên sàn đã mapping

Sửa mã hàng kv sau khi sao chép

    [Arguments]    ${Ma_moi}
    ${Ma_moi}                  set variable        ${Ma_moi}
    set test variable           ${Ma_moi}     ${Ma_moi}
    Update product thr API      none  ${Ma_moi}  none  none   none



Login qua API
    Get BearerToken as suite variable    admin
    #Lấy access token của sàn    lazada
    ${channel_id}     Get lazada channel id thr API     ${lazada_shop2}
    set suite variable    ${channel_id}     ${channel_id}