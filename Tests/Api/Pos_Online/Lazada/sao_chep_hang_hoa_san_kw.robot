*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../Api/api_lazada.robot
Resource           ../../../../Api/Pos_Online/api_pos.robot
Resource           ../../../../Api/Pos_Online/api_lazada.robot
<<<<<<< HEAD
Resource          ../../../../Api/Pos_Online/api_thiet_lap_hang_hoa_lazada.robot
Resource          ../../../../Web/KiotViet/dang_nhap.robot
Resource          ../../../../Api/api_hanghoa.robot
Resource          ../../../../Api/api_lich_su_thao_tac.robot
Resource          ../../../../Api/api_thietlapgia.robot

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
Lấy thông tin hàng hóa cùng ParentItemId
    [Documentation]     cùng có chung ParentItemId
    [Arguments]    ${ParentItemId}
    ${resp1}    Lấy thông tin hàng hóa trên danh sách liên kết     20
=======
Resource           ../../../../Api/Pos_Online/api_thiet_lap_hang_hoa_lazada.robot
Resource           ../../../../Api/api_hanghoa.robot
Resource           ../../../../Api/api_lich_su_thao_tac.robot

*** Variables ***
*** Keywords ***
Kiểm tra đồng bộ tồn giá lên sàn
    [Arguments]    ${lazada_shop}     ${ma_sku_san}     ${ton_moi}    ${gia_moi}
    ${fail_retry}    evaluate     ${retry}-1
    FOR     ${i}     IN RANGE        ${retry}
        ${res}     api_lazada.API GET thông tin hàng hóa trên sàn Lazada      ${lazada_shop}    ${ma_sku_san}
        ${item_id}      get value from json     ${res.json()}     $.Data..ItemId
        ${parent_item_id}    get value from json     ${res.json()}    $.Data..ParentItemId
        ${response}     Get item information via Lazada api     ${parent_item_id}[0]   ${item_id}[0]
        log    ${response.json()['data']['skus'][0]['quantity']}
        ${check1}    run keyword and return status    should be equal as numbers     ${response.json()['data']['skus'][0]['price']}     ${gia_moi}
        ${check2}    run keyword and return status    should be equal as numbers     ${response.json()['data']['skus'][0]['quantity']}    ${ton_moi}
        ${check}    set variable if    '${check1}'=='True' and '${check2}'=='True'     PASS    FAIL
        exit for loop if    '${check}'=='PASS'
        RUN KEYWORD IF     '${check}'=='FAIL'     sleep      ${retry_interval}
        run keyword if     '${i}'=='${fail_retry}'    FAIL      KHÔNG ĐỒNG BỘ ĐƯỢC TỒN GIÁ
    END

Kiểm tra không đồng bộ tồn giá lên sàn
    [Arguments]    ${lazada_shop}     ${ma_sku_san}     ${ton_moi}    ${gia_moi}
    sleep     1m
    ${res}     api_lazada.API GET thông tin hàng hóa trên sàn Lazada      ${lazada_shop}    ${ma_sku_san}
    ${item_id}      get value from json     ${res.json()}     $.Data..ItemId
    ${parent_item_id}    get value from json     ${res.json()}    $.Data..ParentItemId
    ${response}     Get item information via Lazada api     ${parent_item_id}[0]   ${item_id}[0]
    log    ${response.json()['data']['skus'][0]['quantity']}
    should not be equal as numbers     ${response.json()['data']['skus'][0]['price']}     ${gia_moi}
    should not be equal as numbers     ${response.json()['data']['skus'][0]['quantity']}    ${ton_moi}

Thay đổi tồn giá sản phẩm KV
    [Arguments]    ${ma_sp_kv}
    ${ton}    generate random string     2      456789
    ${gia}    generate random string     2      456789
    set test variable    ${ton}    ${ton}
    set test variable    ${gia}    ${gia}000
    Update product thr API     pro    ${ma_sp_kv}     none   ${gia}      ${ton}

Kiếm tra hàng hóa đã tồn tại liên kết
    [Arguments]    ${shop_name}    ${item_inf}      @{check_msg_list}    # ${item_inf} = item ID hoặc item Sku hàng hóa sàn
    ${resp}    Sao chép hàng hóa trên sàn theo ItemId                  ${shop_name}      9930838168
    should contains    ${resp.text}     @{check_msg_list}

Kiểm tra hàng hóa đã sao chép
    [Arguments]     ${lazada_shop}     ${sku_hh_san}    @{check_msg}
    ${resp}    API GET thông tin hàng hóa trên sàn Lazada     ${lazada_shop}    ${sku_hh_san}
    should contains     ${resp.text}     @{check_msg}

Kiểm tra và xóa hàng hóa KV trước khi sao chép
    [Arguments]    ${lazada_shop}    @{list_sku_sp_san}
    ${length}    get length     ${list_sku_sp_san}
    FOR    ${i}    IN RANGE     ${length}
        run keyword and ignore error    delete product thr api         ${list_sku_sp_san}[${i}]
        ${tt_hh}    api get thông tin hàng hóa trên sàn lazada    ${lazada_shop}    ${list_sku_sp_san[${i}]}
        ${check}    run keyword and return status    Should contain    ${tt_hh.text}     KvProductSku":""
        run keyword if    '${check}'=='False'     Xóa mapping HH Lazada bằng sản phẩm trên sàn    ${lazada_shop}    ${list_sku_sp_san[${i}]}
    END

Lấy thông tin hàng hóa cùng ParentItemId
    [Documentation]     cùng có chung ParentItemId
    [Arguments]    ${ParentItemId}
    ${resp1}    Lấy thông tin hàng hóa trên danh sách liên kết     50
>>>>>>> feature/KOL-6000
    ${sku_list}    get value from json    ${resp1.json()}    $..Data[?(@.ParentItemId==${parent_item_id})].ItemSku
    ${itemID_list}    get value from json    ${resp1.json()}    $..Data[?(@.ParentItemId==${parent_item_id})].ItemId
    ${itemName_list}    get value from json    ${resp1.json()}    $..Data[?(@.ParentItemId==${parent_item_id})].ItemName
    ${lenght}    get length     ${itemID_list}
    FOR    ${i}    IN RANGE    ${lenght}
<<<<<<< HEAD
    set test variable     ${sku_hh_${i}}            ${sku_list[${i}]}
    set test variable     ${ten_hh_san_${i}}        ${itemName_list[${i}]}
    set test variable     ${item_id_${i}}           ${itemID_list[${i}]}
=======
        set test variable     ${sku_hh_${i}}            ${sku_list[${i}]}
        set test variable     ${ten_hh_san_${i}}        ${itemName_list[${i}]}
        set test variable     ${item_id_${i}}           ${itemID_list[${i}]}
>>>>>>> feature/KOL-6000
    END

Lấy thông tin hàng hóa theo ItemId
   [Arguments]       ${channel_id}     ${ItemId}
    ${resp1}    Lấy thông tin hàng hóa trên danh sách liên kết     20         ${channel_id}
    ${Item_id}    get value from json    ${resp1.json()}    $..Data[?(@.ItemId==${ItemId})]
    Log     ${ItemId}

Xóa tất cả hàng hóa đã sao chép trên 1 shop
<<<<<<< HEAD
=======
    [Documentation]     Key này sẽ xóa tất cả hàng hóa KV có mã hàng liên quan đến Hàng hóa cần sao chép, vì nếu tồn tại HH KV có mã hàng trùng HH sàn
    ...    thì sẽ không check được hàng hóa của KV có mã hàng trùng với SKU sàn
>>>>>>> feature/KOL-6000
    [Arguments]    ${ten_shop}
    ${channel_id}    get lazada channel id thr api   ${ten_shop}
    Lấy thông tin cấu hình thiết lập            lazada      ${channel_id}
    Tùy chỉnh đồng bộ mapping hàng hóa          lazada    False
    ${tt_hh}    Lấy thông tin hàng hóa trên danh sách liên kết     50     ${channel_id}
    ${list_item_id}     get value from json   ${tt_hh.json()}     $.Data..ItemId
<<<<<<< HEAD
=======
    ${list_item_sku_san}     get value from json   ${tt_hh.json()}     $.Data..ItemSku
>>>>>>> feature/KOL-6000
    ${list_item_sku}     get value from json   ${tt_hh.json()}     $.Data..KvProductSku
    log    ${list_item_sku}
    log     ${list_item_id}
    ${length}    get length     ${list_item_id}
    FOR    ${i}    IN RANGE     ${length}
<<<<<<< HEAD
    run keyword and ignore error    delete product thr api         ${list_item_sku}[${i}]
    ${tt_hh}    api get thông tin hàng hóa trên sàn lazada    ${ten_shop}    ${list_item_id[${i}]}
    ${check}    run keyword and return status    Should contain    ${tt_hh.text}     KvProductSku":""
    run keyword if    '${check}'=='False'     api_lazada.Xóa mapping HH Lazada bằng sản phẩm trên sàn    ${ten_shop}    ${list_item_id[${i}]}
=======
        run keyword and ignore error    delete product thr api         ${list_item_sku_san}[${i}]
        ${tt_hh}    api get thông tin hàng hóa trên sàn lazada    ${ten_shop}    ${list_item_id[${i}]}
        ${check}    run keyword and return status    Should contain    ${tt_hh.text}     KvProductSku":""
        run keyword if    '${check}'=='False'     api_lazada.Xóa mapping HH Lazada bằng sản phẩm trên sàn    ${ten_shop}    ${list_item_id[${i}]}
>>>>>>> feature/KOL-6000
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
<<<<<<< HEAD
    should be equal as strings    ${List_ten_sp_lazada[${i}]}      ${List_ten_hh_kv[${i}]}
    END
    ${length}    get length      ${List_sku_hh_lazada}
    FOR    ${i}    IN RANGE      ${length}
    should be equal as strings    ${List_sku_hh_lazada[${i}]}      ${list_mahh_kv[${i}]}
=======
        should be equal as strings    ${List_ten_sp_lazada[${i}]}      ${List_ten_hh_kv[${i}]}
        END
    ${length}    get length      ${List_sku_hh_lazada}
    FOR    ${i}    IN RANGE      ${length}
        should be equal as strings    ${List_sku_hh_lazada[${i}]}      ${list_mahh_kv[${i}]}
>>>>>>> feature/KOL-6000
    END

Kiểm tra mapping hàng hóa trước khi sao chép
    [Arguments]    ${shop_name}   ${sku_sp_lazada}
    ${res}    API GET thông tin hàng hóa trên sàn Lazada          ${shop_name}       ${sku_sp_lazada}
    Log    ${res}
    ${check}    run keyword and return status      should contain               ${res.text}         "KvProductSku":""
<<<<<<< HEAD
    run keyword if    '${check}'=='True'     run keyword    Sao chép hàng hóa trên sàn theo ItemId

Kiểm tra sau khi sao chép hàng đã có lk
  [Arguments]     ${ten_shop}     ${ten_hang_hoa}      ${Code}
    ${channel_id}    get lazada channel id thr api   ${ten_shop}
    ${tt_hh}    Lấy thông tin hàng hóa đã sao chép tại danh mục hàng hóa      ${ten_hang_hoa}
    Log      ${tt_hh}
    ${check}    run keyword and return status      should contain               ${${tt_hh}.text}         'Code': '${Code}'
=======
    run keyword if    '${check}'=='True'     run keyword    Sao chép hàng hóa trên sàn theo ItemId    ${shop_name}   ${sku_sp_lazada}

Kiểm tra sau khi sao chép hàng đã có lk
    [Arguments]     ${ten_shop}     ${ten_hang_hoa}      ${code}
    ${channel_id}    get lazada channel id thr api   ${ten_shop}
    ${tt_hh}    Lấy thông tin hàng hóa đã sao chép tại danh mục hàng hóa      ${ten_hang_hoa}
    Log      ${tt_hh}
    ${check}    run keyword and return status      should contain               ${tt_hh.text}         "Code":"${code}"
>>>>>>> feature/KOL-6000
    run keyword if    '${check}'=='False'     fail     Sao chép hàng hóa thất bại do sp trên sàn đã mapping

Sửa mã hàng kv sau khi sao chép
    [Arguments]   ${Ma_sp}    ${Ma_moi}
    ${Ma_moi}                  set variable        ${Ma_moi}
    set test variable           ${Ma_moi}     ${Ma_moi}
    Update product thr API      none     ${Ma_sp}    ${Ma_moi}    none   none

Hủy lk hàng hóa khi đang bật auto mapping
<<<<<<< HEAD
     [Arguments]    ${shop_name}    ${sku_sp_san}
     ${res}    API GET thông tin hàng hóa trên sàn Lazada       ${shop_name}           ${sku_sp_san}
     ${check}    run keyword and return status      should contain               ${res.text}         KvProductSku":""
     run keyword if    '${check}'=='False'     Xóa mapping HH Lazada bằng sản phẩm trên sàn khi đang bật auto mapping       ${shop_name}    ${sku_sp_san}
=======
     [Arguments]    ${shop_name}    ${sku_sp_san}    @{check_msg_list}
     ${resp}    Xóa mapping HH Lazada bằng sản phẩm trên sàn khi đang bật auto mapping       ${shop_name}    ${sku_sp_san}
     should contains      ${resp.text}    @{check_msg_list}
>>>>>>> feature/KOL-6000

Kiểm tra đồng bộ giá trên lazada thông qua API
    [Arguments]     ${shop_name}      ${gia}       ${sku_sp_san}
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra đồng bộ giá trên lazada    ${shop_name}     ${gia}     ${sku_sp_san}

Kiểm tra đồng bộ giá trên lazada
    [Arguments]      ${shop_name}     ${gia}    ${sku_sp_san}
    ${response}      Get item information via lazada api     ${shop_name}     ${sku_sp_san}
    ${gia_lazada}    Get data from response json   ${response.json()}     $..original_price
    should be equal as numbers           ${gia_lazada}      ${gia}

Kiểm tra đồng bộ tồn kho trên Lazada thông qua API
    [Arguments]     ${ma_sku_san}    ${ton}
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra đồng bộ tồn kho trên Lazada     ${ma_sku_san}    ${ton}

Kiểm tra đồng bộ tồn kho trên Lazada
    [Arguments]     ${ma_sku_san}    ${ton}
    ${res}     api_lazada.API GET thông tin hàng hóa trên sàn Lazada      ${lazada_shop}    ${ma_sku_san}
    ${item_id}      get value from json     ${res.json()}     $.Data..ItemId
    ${parent_item_id}    get value from json     ${res.json()}    $.Data..ParentItemId
    ${response}     Get item information via Lazada api     ${parent_item_id}[0]   ${item_id}[0]
    log    ${response.json()['data']['skus'][0]['quantity']}
    should be equal as numbers     ${response.json()['data']['skus'][0]['quantity']}    ${ton}

<<<<<<< HEAD
Kiểm tra nội dung đồng bộ trên lịch sử thao tác khi tắt đồng bộ tồn giá
    [Arguments]    @{noi_dung}
    FOR     ${i}    IN RANGE     ${retry}
    {check}    run keyword and return status     Kiểm tra nội dung lịch sử thao tác     @{noi_dung}
    should be equal as strings      ${check}     False
        #exit for loop if     ${check}
       # run keyword if     '${check}'=='False'    sleep     ${retry_interval}
        #run keyword if          '${i}'=='3'    FAIL     ${TEST_TAGS} Lịch sử thao tác không có nội dung ${noi_dung}
    END
=======
>>>>>>> feature/KOL-6000
Kiểm tra nội dung đồng bộ trên lịch sử thao tác khi bật đồng bộ tồn giá
    [Arguments]    ${ma_sp_kv}    @{noi_dung}
    ${resp}    Lấy nội dung Lịch sử thao tác trang 1 qua API
    ${value}    get value from json    ${resp.json()}   $..Data[?(@.SubContent=~'${ma_sp_kv}')].Id
    log    ${value}
    FOR    ${i}    IN     @{value}
<<<<<<< HEAD
    ${resp}    Lấy nội dung chi tiết Lịch sử thao tác theo id lịch sử     ${i}
    ${check}    run keyword and return status     should contains    ${resp.text}    @{noi_dung}
    exit for loop if    ${check}
    run keyword if    '${check}'=='False'    sleep   1s
    run keyword if     '${i}'=='${value}[-1]' and '${check}'=='False'    fail
=======
        ${resp}    Lấy nội dung chi tiết Lịch sử thao tác theo id lịch sử     ${i}
        ${check}    run keyword and return status     should contains    ${resp.text}    @{noi_dung}
        exit for loop if    ${check}
        run keyword if    '${check}'=='False'    sleep   1s
        run keyword if     '${i}'=='${value}[-1]' and '${check}'=='False'    fail
>>>>>>> feature/KOL-6000
    END

Login qua API
    [Arguments]      ${shop_name}
    Get BearerToken as suite variable    admin
<<<<<<< HEAD
    #Lấy access token của sàn    lazada
    ${channel_id}     Get lazada channel id thr API     ${shop_name}
    set suite variable    ${channel_id}     ${channel_id}
=======
    ${channel_id}     Get lazada channel id thr API     ${shop_name}
    set suite variable       ${channel_id}     ${channel_id}
>>>>>>> feature/KOL-6000

Lấy ID bảng giá theo tên bảng giá
    [Arguments]    ${ten_bang_gia}
    ${id_bang_gia}    get id của bảng giá qua api     ${ten_bang_gia}
    set test variable     ${id_bang_gia}     ${id_bang_gia}

Kiểm tra thông tin hàng hóa trong bảng giá
    [Arguments]   ${so_luong}     ${id_bang_gia}      ${Code}
    ${resp1}     Lấy thông tin hàng hóa trong bảng giá    ${so_luong}        ${id_bang_gia}
    Log    ${resp1}
    ${check}    run keyword and return status      should contain                ${resp1.text}      "Code":"${Code}"
    run keyword if    '${check}'=='False'     fail     Hàng hóa không có trong bảng giá

<<<<<<< HEAD
Xóa HH vừa sao chép theo item_id
     [Arguments]    ${ten_shop}    ${Item_id}
    ${channel_id}    get lazada channel id thr api   ${ten_shop}
    Lấy thông tin cấu hình thiết lập            lazada      ${channel_id}
    Tùy chỉnh đồng bộ mapping hàng hóa          lazada    False
    run keyword and ignore error    delete product thr api        ${Item_id}
    ${tt_sp_san}    api get thông tin hàng hóa trên sàn lazada    ${ten_shop}    ${Item_id}
    {check}    run keyword and return status    Should contain    ${tt_sp_san.text}     KvProductSku":""
    run keyword if    '${check}'=='False'     api_lazada.Xóa mapping HH Lazada bằng sản phẩm trên sàn    ${ten_shop}    ${Item_id}
=======
Xóa HH vừa sao chép theo item sku
    [Arguments]    ${ten_shop}    ${item_sku}    # có thể truyền item id, hoặc tên hàng hóa
    ${channel_id}    get lazada channel id thr api   ${ten_shop}
    Lấy thông tin cấu hình thiết lập            lazada      ${channel_id}
    Tùy chỉnh đồng bộ mapping hàng hóa          lazada    False
    ${resp}    API GET thông tin hàng hóa trên sàn Lazada      ${ten_shop}    ${item_sku}
    ${item_sku}    set variable    ${resp.json()['Data'][0]['ItemSku']}
    run keyword and ignore error    delete product thr api        ${item_sku}
    ${tt_sp_san}    api get thông tin hàng hóa trên sàn lazada    ${ten_shop}    ${item_sku}
    ${check}    run keyword and return status    Should contain    ${tt_sp_san.text}     KvProductSku":""
    run keyword if    '${check}'=='False'     api_lazada.Xóa mapping HH Lazada bằng sản phẩm trên sàn    ${ten_shop}    ${item_sku}
>>>>>>> feature/KOL-6000

Xóa HH vừa sao chép theo Parent_Id
    [Arguments]    ${ten_shop}     ${parent_item_id}
    ${channel_id}    get lazada channel id thr api   ${ten_shop}
    Lấy thông tin cấu hình thiết lập            lazada      ${channel_id}
    Tùy chỉnh đồng bộ mapping hàng hóa          lazada    False
    ${tt_hh}    Lấy thông tin hàng hóa trên danh sách liên kết     50     ${channel_id}
    ${sku_list}    get value from json    ${tt_hh.json()}    $..Data[?(@.ParentItemId==${parent_item_id})].ItemSku
    ${list_item_id}   get value from json    ${tt_hh.json()}    $..Data[?(@.ParentItemId==${parent_item_id})].ItemId
    ${list_item_sku}     get value from json   ${tt_hh.json()}     $.Data..KvProductSku
    log    ${list_item_sku}
    log     ${list_item_id}
    ${length}    get length     ${list_item_id}
    FOR    ${i}    IN RANGE     ${length}
<<<<<<< HEAD
    run keyword and ignore error    delete product thr api         ${list_item_sku}[${i}]
    ${tt_hh}    api get thông tin hàng hóa trên sàn lazada    ${ten_shop}    ${list_item_id[${i}]}
    ${check}    run keyword and return status    Should contain    ${tt_hh.text}     KvProductSku":""
    run keyword if    '${check}'=='False'     api_lazada.Xóa mapping HH Lazada bằng sản phẩm trên sàn    ${ten_shop}    ${list_item_id[${i}]}
    END
=======
        run keyword and ignore error    delete product thr api         ${list_item_sku}[${i}]
        ${tt_hh}    api get thông tin hàng hóa trên sàn lazada    ${ten_shop}    ${list_item_id[${i}]}
        ${check}    run keyword and return status    Should contain    ${tt_hh.text}     KvProductSku":""
        run keyword if    '${check}'=='False'     api_lazada.Xóa mapping HH Lazada bằng sản phẩm trên sàn    ${ten_shop}    ${list_item_id[${i}]}
    END
>>>>>>> feature/KOL-6000
