*** Settings ***
Resource           ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../../Api/api_tiktok.robot
Resource           ../../../../../Api/Pos_Online/api_pos.robot
Resource           ../../../../../Api/Pos_Online/api_tiktok.robot

*** Variables ***
${ma_hh_kv}                     taodhtiktok473re3r1
${ten_hh_kv}                     taodhtiktok473re3r1 Tạo đơn đặt hàng sàn tiktok
@{list_sku_san_pham}            SP9555557636
@{sku_tc_8760}                kol8760TIKTOKr546
*** Keywords ***
Kiểm tra và hủy liên kết hh đối với sp trên sàn
    [Arguments]    ${sku_sp_san}
    ${res}    API GET thông tin hàng hóa trên sàn tiktok          ${tiktok_shop}       ${sku_sp_san}
    ${check}    run keyword and return status      should contain               ${res.text}         KvProductSku":""
    run keyword if    '${check}'=='False'     Xóa mapping hàng hóa trên sàn tiktok     ${tiktok_shop}    ${sku_sp_san}

Lấy thông tin hàng hóa sàn Tiktok
    [Arguments]    ${sku_hh}
    ${resp}    api get thông tin hàng hóa trên sàn tiktok     ${tiktok_shop}    ${sku_hh}
    set test variable     ${ten_hh_san}     ${resp.json()['Data'][0]['ItemName']}
    set test variable     ${item_id}     ${resp.json()['Data'][0]['ItemId']}

Tạo đơn trả hàng hoàn tiền sàn Tiktok
    [Arguments]     ${order_id}    ${reverse_status_value}=1     #    reverse_status_value đƠN Hủy về tab chưa xử lý, có hiện button đồng ý, từ chối hủy đơn trên tab đơn hủy
    ${reverse_order_id}    Tạo - sửa đơn trả hàng hoàn tiền tiktok     ${order_id}                 1
    set test variable     ${reverse_order_id}    ${reverse_order_id}
    Call webhook tiktok                             ${order_id}             ${tiktok_shop}

Kiểm tra đơn hàng ở tab đơn hủy theo trạng thái đã xử lý
    [Arguments]     ${reverse_order_id}     @{check_msg}    #    reverse_order_id = ReturnId
    wait until keyword succeeds     ${retry}x     ${retry_interval}    Kiểm tra đơn hàng ở tab Trả hàng hoàn tiền    ${reverse_order_id}     2    #filter = 2 trạng thái đã xử lý
    ${check}     Lấy danh sách đơn hàng trả hàng hoàn tiền    2
    ${return_stt}    get value from json      ${check.json()}    $..returnRequests[?(@.ReturnId == ${reverse_order_id})].TiktokShopReturnStatus
    should be equal as strings     ${return_stt}[0]    ${check_msg}[0]

Kiểm tra đơn hàng ở tab đơn hủy theo trạng thái chưa xử lý
    [Arguments]     ${reverse_order_id}     @{check_msg}    #    reverse_order_id = ReturnId
    wait until keyword succeeds      ${retry}x     ${retry_interval}    Kiểm tra đơn hàng ở tab Trả hàng hoàn tiền    ${reverse_order_id}     1    #filter = 1 trạng thái chưa xử lý
    ${check}     Lấy danh sách đơn hàng trả hàng hoàn tiền     1
    ${return_stt}    get value from json      ${check.json()}    $..returnRequests[?(@.ReturnId == ${reverse_order_id})].TiktokShopReturnStatus
    should be equal as strings     ${return_stt}[0]    ${check_msg}[0]

Thay đổi tồn của sản phẩm
    [Arguments]    ${ma_sp_kv}    
    set test variable           ${ton_moi}     100
    Update product thr API      pro     ${ma_sp_kv}     none     none   ${ton_moi}

Kiểm tra đồng bộ tồn kho trên tiktok
    [Arguments]     ${input_tiktok}     ${input_product}     ${ton_moi}
    ${response}      Get item information via tiktok api   ${input_tiktok}     ${input_product}
    ${ton_tiktok}    Get data from response json   ${response.json()}     $..available_stock
    should be equal as numbers    ${ton_tiktok}     ${ton_moi}

Kiểm tra đồng bộ tồn kho trên tiktok thông qua API
    [Arguments]     ${input_tiktok}     ${input_product}     ${ton_moi}
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra đồng bộ tồn kho trên tiktok   ${input_tiktok}     ${input_product}    ${ton_moi}

Kiểm tra đồng bộ tồn kho trên tiktok qua API khi đồng bộ theo tồn kho - đặt hàng
    [Arguments]     ${input_tiktok}     ${input_product}        ${ma_hh_kv}     ${ton_moi}
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra đồng bộ tồn kho trên tiktok khi đồng bộ theo tồn kho - đặt hàng   ${input_tiktok}     ${input_product}        ${ma_hh_kv}     ${ton_moi}

Kiểm tra đồng bộ tồn kho trên tiktok khi đồng bộ theo tồn kho - đặt hàng
    [Arguments]     ${input_tiktok}     ${input_product}        ${ma_hh_kv}     ${ton_moi}
    ${response}      Get item information via tiktok api   ${input_tiktok}     ${input_product}
    ${ton_tiktok}    Get Value From Json    ${response.json()}     $..available_stock
    ${lenght}       get length    ${ton_tiktok}
    ${resp}    Get product kv Info thr API      ${ma_hh_kv}
    ${khach_dat}    get value from json    ${resp.json()}       $..Data[1].Reserved
    ${khach_dat}    set variable     ${khach_dat}[0]
    FOR     ${i}    IN RANGE    ${lenght}
        ${so_luong}     evaluate    ${ton_moi}-${khach_dat}
        set test variable    ${ton_tiktok_${i}}        ${ton_tiktok}[${i}]
        log    ${ton_tiktok_${i}}
        ${check}    run keyword and return status    should be equal as numbers    ${ton_tiktok_${i}}     ${so_luong}
        exit for loop if     ${check}
    END
    should be equal as numbers    ${ton_tiktok_${i}}     ${so_luong}

Tạo đơn đặt hàng Tiktok
    [Arguments]    ${list_sku_san_pham}
    ${order_id}    Tạo đơn đặt hàng tiktok qua API     ${list_sku_san_pham}      ${tiktok_shop}
    Tạo order settlements cho đơn tiktok            ${order_id}       ${tiktok_shop}
    Call webhook tiktok         ${order_id}         ${tiktok_shop}
    set test variable           ${order_id}         ${order_id}

Kiểm tra đơn hàng tiktok trong DS chưa xử lý
    [Arguments]     ${order_id}
    wait until keyword succeeds      ${retry}x    ${retry_interval}     Tìm đơn đặt hàng theo tab       ${order_id}     unprocessed

Kiểm tra đơn hàng tiktok trong DS đã xử lý
    [Arguments]     ${order_id}
    wait until keyword succeeds      ${retry}x    ${retry_interval}     Tìm đơn đặt hàng theo tab       ${order_id}     processed

Kiểm tra đơn hàng không ở trạng thái chưa sẵn sàng giao
    [Arguments]     ${order_id}
    ${check}    run keyword and return status     Tìm đơn đặt hàng theo tab                       ${order_id}     unprocessed   order_process=1
    should be equal as strings     ${check}       False

Kiểm tra đơn hàng trong danh sách lỗi Pos Online
    [Arguments]    ${ma_dh_kv}    @{check_msg}
    wait until keyword succeeds    ${retry}x     ${retry_interval}     Kiểm tra danh sách đơn hàng lỗi Pos Online   ${ma_dh_kv}
    ${res}    Tìm kiếm đơn đặt hàng trên danh sách đồng bộ lỗi         ${ma_dh_kv}
    should contains      ${res.text}    @{check_msg}

Kiểm tra danh sách đơn hàng lỗi Pos Online
    [Arguments]    ${ma_dh_kv}
    ${response}     Lấy danh sách đơn hàng lỗi Pos Online    ${ma_dh_kv}
    should contain    ${response.text}      ${ma_dh_kv}

Lấy danh sách đơn hàng lỗi Pos Online
    [Arguments]    ${ma_dh_kv}=${EMPTY}
    ${order_filter}     set variable if    '${ma_dh_kv}'!='${EMPTY}'    &orderCode=${ma_dh_kv}      ${EMPTY}
    ${headers}          Create Dictionary    Authorization=${bearertoken}     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}    accept=application/json
    Create Session      API    ${CHANNEL_API}    headers=${headers}    timeout=${timeout}     max_retries=${max_retries}
    ${response}=        Get Request    API    /omnichannel/getChannelOrderSyncError?channelIds=${channel_id}&top=20&skip=0&channelType=&orderCode=&otherSearchTerm=&branchIds=&keySearchProduct=
    Log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Chờ đến khi hóa đơn tạo thành công
    [Arguments]     ${ma_hd_kv}
    wait until keyword succeeds    ${retry}x    ${retry_interval}     Get invoice id       ${ma_hd_kv}

Chờ đến khi hóa đơn ra khỏi danh sách lỗi
    [Arguments]     ${ma_dh}
    wait until keyword succeeds     ${retry}x    ${retry_interval}    Kiểm tra hóa đơn không nằm trong danh sách lỗi     ${ma_dh}

Kiểm tra hóa đơn không nằm trong danh sách lỗi
    [Arguments]     ${ma_dh}
    ${stt}    ${resp}    run keyword and ignore error     Tìm kiếm hóa đơn trên danh sách đồng bộ lỗi        ${ma_dh}
    should be equal as strings     ${stt}    FAIL
    should not contain      ${resp}       "Code":"HDTTS_${ma_dh}"

Kiểm tra đơn hàng không nằm trong danh sách lỗi Pos Online
    [Arguments]    ${ma_dh_kv}
    ${response}     Lấy danh sách đơn hàng lỗi Pos Online    ${ma_dh_kv}
    wait until keyword succeeds    ${retry}x     ${retry_interval}      should not contain       ${response.text}      ${ma_dh_kv}

Chờ đến khi đơn hàng tạo thành công
    [Arguments]     ${ma_dh_kv}
    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Assert order exist succeed    ${ma_dh_kv}

Tính số lượng hàng cần nhập theo số lượng khách đã đặt hàng
    [Arguments]    ${ma_hh}
    ${resp}    Get product kv Info thr API      ${ma_hh}
    ${khach_dat}    get value from json    ${resp.json()}       $..Data[1].Reserved
    ${khach_dat}    set variable     ${khach_dat}[0]
    ${so_luong}  evaluate    ${khach_dat}+10
    set test variable    ${so_luong_can_nhap}     ${so_luong}

Kiểm tra đơn hàng không tồn tại trong danh sách đặt hàng
    [Arguments]     ${ma_dh_kv}
    sleep  60s
    ${response}    Tìm kiếm đơn hàng trong danh sách đặt hàng      ${ma_dh_kv}
    ${get_total_value}    Get Value From Json    ${response.json()}    $.Total
    should be equal as strings    ${get_total_value}[0]     0