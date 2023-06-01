*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../Api/api_lazada.robot
Resource           ../../../../Api/Pos_Online/api_pos.robot
Resource           ../../../../Api/Pos_Online/api_lazada.robot
Resource           ../../../../Api/Pos_Online/api_thiet_lap_hang_hoa_lazada.robot
Resource           ../../../../Api/api_hanghoa.robot
Resource           ../../../../Api/api_lich_su_thao_tac.robot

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
    [Documentation]     Key này sẽ xóa tất cả hàng hóa KV có mã hàng liên quan đến Hàng hóa cần sao chép, vì nếu tồn tại HH KV có mã hàng trùng HH sàn
    ...    thì sẽ không check được hàng hóa của KV có mã hàng trùng với SKU sàn
    [Arguments]    ${ten_shop}
    ${channel_id}    get lazada channel id thr api   ${ten_shop}
    Lấy thông tin cấu hình thiết lập            lazada      ${channel_id}
    Tùy chỉnh đồng bộ mapping hàng hóa          lazada      ${False}
    ${tt_hh}    Lấy thông tin hàng hóa trên danh sách liên kết     50     ${channel_id}
    ${list_item_id}     get value from json   ${tt_hh.json()}     $.Data..ItemId
    ${list_item_sku_san}     get value from json   ${tt_hh.json()}     $.Data..ItemSku
    ${list_item_sku}     get value from json   ${tt_hh.json()}     $.Data..KvProductSku
    log    ${list_item_sku}
    log     ${list_item_id}
    ${length}    get length     ${list_item_id}
    FOR    ${i}    IN RANGE     ${length}
        run keyword and ignore error    delete product thr api         ${list_item_sku_san}[${i}]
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
    ${length}    get length      ${List_sku_hh_lazada}
    FOR    ${i}    IN RANGE      ${length}
        should be equal as strings    ${List_sku_hh_lazada[${i}]}      ${list_mahh_kv[${i}]}
    END

Kiểm tra mapping hàng hóa trước khi sao chép
    [Arguments]    ${shop_name}   ${sku_sp_lazada}  ${ma_hh_kv}
    ${res}    API GET thông tin hàng hóa trên sàn Lazada          ${shop_name}       ${sku_sp_lazada}
    Log    ${res}
    ${check}    run keyword and return status      should contain               ${res.text}         "KvProductSku":""
    run keyword if    '${check}'=='True'     run keyword    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Lazada       ${sku_sp_lazada}    ${ma_hh_kv}     ${shop_name}

Kiểm tra sau khi sao chép hàng đã có lk
    [Arguments]     ${ten_shop}     ${ten_hang_hoa}      ${code}
    ${channel_id}    get lazada channel id thr api   ${ten_shop}
    ${tt_hh}    Lấy thông tin hàng hóa đã sao chép tại danh mục hàng hóa      ${ten_hang_hoa}
    Log      ${tt_hh}
    ${check}    run keyword and return status      should contain               ${tt_hh.text}         "Code":"${code}"
    run keyword if    '${check}'=='False'     fail     Sao chép hàng hóa thất bại do sp trên sàn đã mapping

Sửa mã hàng kv sau khi sao chép
    [Arguments]   ${Ma_sp}    ${Ma_moi}
    ${Ma_moi}                  set variable        ${Ma_moi}
    set test variable           ${Ma_moi}     ${Ma_moi}
    Update product thr API      none     ${Ma_sp}    ${Ma_moi}    none   none

Hủy lk hàng hóa khi đang bật auto mapping
    [Arguments]    ${shop_name}    ${sku_sp_san}    @{check_msg_list}
    ${resp}    Xóa mapping HH Lazada bằng sản phẩm trên sàn khi đang bật auto mapping       ${shop_name}    ${sku_sp_san}
    should contains      ${resp.text}    @{check_msg_list}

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

Kiểm tra nội dung đồng bộ trên lịch sử thao tác khi bật đồng bộ tồn giá
    [Arguments]    ${ma_sp_kv}    @{noi_dung}
    ${resp}    Lấy nội dung Lịch sử thao tác trang 1 qua API
    ${value}    get value from json    ${resp.json()}   $..Data[?(@.SubContent=~'${ma_sp_kv}')].Id
    log    ${value}
    FOR    ${i}    IN     @{value}
        ${resp}    Lấy nội dung chi tiết Lịch sử thao tác theo id lịch sử     ${i}
        ${check}    run keyword and return status     should contains    ${resp.text}    @{noi_dung}
        exit for loop if    ${check}
        run keyword if    '${check}'=='False'    sleep   1s
        run keyword if     '${i}'=='${value}[-1]' and '${check}'=='False'    fail
    END

Kiểm tra nội dung đồng bộ trên lịch sử thao tác khi tắt đồng bộ tồn giá
    [Arguments]    ${ma_sp_kv}    @{noi_dung}
    sleep    30s
    ${resp}    Lấy nội dung Lịch sử thao tác trang 1 qua API
    ${value}    get value from json    ${resp.json()}   $..Data[?(@.SubContent=~'${ma_sp_kv}')].Id
    log    ${value}
    FOR    ${i}    IN     @{value}
        ${resp}    Lấy nội dung chi tiết Lịch sử thao tác theo id lịch sử     ${i}
        should not contains    ${resp.text}    @{noi_dung}
    END

Login qua API
    [Arguments]      ${shop_name}
    Get BearerToken as suite variable    admin
    ${channel_id}     Get lazada channel id thr API     ${shop_name}
    set suite variable       ${channel_id}     ${channel_id}

Lấy ID bảng giá theo tên bảng giá
    [Arguments]    ${ten_bang_gia}
    ${id_bang_gia}    get id của bảng giá qua api     ${ten_bang_gia}
    set test variable     ${id_bang_gia}     ${id_bang_gia}

Kiểm tra thông tin hàng hóa trong bảng giá
    [Arguments]   ${so_luong}     ${id_bang_gia}      ${Code}
    ${resp1}     Lấy thông tin hàng hóa trong bảng giá    ${so_luong}        ${id_bang_gia}
    Log    ${resp1.text}
    ${check}    run keyword and return status      should contain                ${resp1.text}      "Code":"${Code}"
    run keyword if    '${check}'=='False'     fail     Hàng hóa không có trong bảng giá

Xóa HH vừa sao chép theo item_id
     [Arguments]    ${ten_shop}    ${Item_id}
    ${channel_id}    get lazada channel id thr api   ${ten_shop}
    Lấy thông tin cấu hình thiết lập            lazada      ${channel_id}
    Tùy chỉnh đồng bộ mapping hàng hóa          lazada    False
    run keyword and ignore error    delete product thr api        ${Item_id}
    ${tt_sp_san}    api get thông tin hàng hóa trên sàn lazada    ${ten_shop}    ${Item_id}
    ${check}    run keyword and return status    Should contain    ${tt_sp_san.text}     KvProductSku":""
    run keyword if    '${check}'=='False'     api_lazada.Xóa mapping HH Lazada bằng sản phẩm trên sàn    ${ten_shop}    ${Item_id}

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
        run keyword and ignore error    delete product thr api         ${list_item_sku}[${i}]
        ${tt_hh}    api get thông tin hàng hóa trên sàn lazada    ${ten_shop}    ${list_item_id[${i}]}
        ${check}    run keyword and return status    Should contain    ${tt_hh.text}     KvProductSku":""
        run keyword if    '${check}'=='False'     api_lazada.Xóa mapping HH Lazada bằng sản phẩm trên sàn    ${ten_shop}    ${list_item_id[${i}]}
    END

Kiểm tra lỗi khi sao chép hàng đã có liên kết
   [Arguments]    ${ten_shop}     ${item_id}
   ${resp}      Sao chép hàng hóa trên sàn theo ItemId        ${ten_shop}     ${item_id}
   should be equal as strings    ${resp.json()['error']}      Không hỗ trợ sao chép cho hàng đã liên kết