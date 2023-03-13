*** Settings ***
Resource           ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../Api/Pos_Online/api_facebook_pos.robot
Resource           ../../../Api/api_don_hang_facebook_pos.robot

Suite Setup       Get BearerToken as suite variable      admin

*** Variables ***
${product_code_fbpos}       AutoFBPosProductLodate
${page_fb_1}                Thời trang công sở
${ten_lo}                   ABC
${so_luong_ban}             1

*** Test Cases ***
Tạo đơn với hàng lô date có 1 dòng
    [Tags]      KOL-18898        fb-pos-api      smoke       fb-pos-smoke
    Kiểm tra hàng hóa lodate KV đã được tạo      ${product_code_fbpos}    ${product_code_fbpos}        ${ten_lo}
    Thêm mới khách hàng trên facebook pos        ${page_fb_1}
    Tạo hóa đơn lodate trên facebook pos         Facebook       ${id_kh}    ${product_code_fbpos}     ${ten_lo}     ${so_luong_ban}
    Kiểm tra hóa đơn tạo thành công              ${ma_hd}        ${id_kh}
    Kiểm tra thông tin hóa đơn trên MHQL         ${ma_hd}        ${product_code_fbpos}     ${ten_lo}

Tạo đơn với hàng lô date có nhiều dòng
    [Tags]      KOL-18896        fb-pos-api
    Kiểm tra hàng hóa lodate KV đã được tạo      ${product_code_fbpos}    ${product_code_fbpos}        ${ten_lo}
    Thêm mới khách hàng trên facebook pos        ${page_fb_1}
    Tạo hóa đơn lodate có nhiều dòng trên facebook pos           Facebook    ${id_kh}    ${product_code_fbpos}     ${ten_lo}     ${so_luong_ban}
    Kiểm tra hóa đơn tạo thành công              ${ma_hd}        ${id_kh}
    Kiểm tra thông tin hóa đơn nhiều dòng trên MHQL              ${ma_hd}        ${product_code_fbpos}     ${ten_lo}

Tạo hóa đơn lodate với số lượng bán > số lượng lô tồn
    [Tags]      KOL-18899        fb-pos-api
    Kiểm tra hàng hóa lodate KV đã được tạo      ${product_code_fbpos}    ${product_code_fbpos}        ${ten_lo}
    Thêm mới khách hàng trên facebook pos        ${page_fb_1}
    Tạo hóa đơn lodate với số lượng bán > số lượng lô tồn trên facebook pos     Facebook   ${id_kh}    ${product_code_fbpos}     ${ten_lo}     ${so_luong_ban}

Xử lý đơn đặt hàng lô date thành hóa đơn
    [Tags]      KOL-18900       fb-pos-api       smoke       fb-pos-smoke
    Kiểm tra hàng hóa lodate KV đã được tạo      ${product_code_fbpos}    ${product_code_fbpos}        ${ten_lo}
    Thêm mới khách hàng trên facebook pos        ${page_fb_1}
    Tạo đơn đặt hàng lodate trên facebook pos                 Facebook    ${id_kh}    ${product_code_fbpos}     ${ten_lo}     ${so_luong_ban}
    Tạo hóa đơn lodate từ đơn đặt hàng trên facebook pos      Facebook    ${ma_dh}    ${id_kh}    ${product_code_fbpos}     ${ten_lo}     ${so_luong_ban}
    Kiểm tra thông tin hóa đơn trên MHQL          ${ma_hd}        ${product_code_fbpos}     ${ten_lo}
    Kiểm tra trạng thái đơn đặt hàng sau khi tạo hóa đơn          ${ma_dh}

*** Keywords ***
Thêm mới khách hàng trên facebook pos
    [Arguments]    ${page_fb_1}
    ${id_kh}       Thêm mới thông tin khách hàng trên facebook pos              ${page_fb_1}
    Set test variable     ${id_kh}    ${id_kh}

Tạo đơn đặt hàng lodate trên facebook pos
    [Arguments]     ${ten_kenh_ban}    ${id_kh}    ${product_code_fbpos}     ${ten_lo}     ${so_luong_ban}
    ${ma_dh}        Tạo đơn đặt hàng lodate       ${ten_kenh_ban}       ${id_kh}    ${product_code_fbpos}     ${ten_lo}     ${so_luong_ban}
    Set test variable     ${ma_dh}     ${ma_dh}

Tạo hóa đơn lodate trên facebook pos
    [Arguments]     ${ten_kenh_ban}    ${id_kh}    ${product_code_fbpos}     ${ten_lo}     ${so_luong_ban}
    ${ma_hd}        Tạo hóa đơn lodate      ${ten_kenh_ban}       ${id_kh}    ${product_code_fbpos}     ${ten_lo}     ${so_luong_ban}
    Set test variable     ${ma_hd}     ${ma_hd}

Tạo hóa đơn lodate có nhiều dòng trên facebook pos
    [Arguments]     ${ten_kenh_ban}    ${id_kh}    ${product_code_fbpos}     ${ten_lo}     ${so_luong_ban}
    ${ma_hd}        Tạo hóa đơn lodate có nhiều dòng       ${ten_kenh_ban}       ${id_kh}    ${product_code_fbpos}     ${ten_lo}     ${so_luong_ban}
    Set test variable     ${ma_hd}     ${ma_hd}

Tạo hóa đơn lodate từ đơn đặt hàng trên facebook pos
    [Arguments]     ${ten_kenh_ban}   ${ma_dh}    ${id_kh}    ${product_code_fbpos}     ${ten_lo}     ${so_luong_ban}
    ${ma_hd}        Tạo hóa đơn lodate từ đơn đặt hàng     ${ten_kenh_ban}   ${ma_dh}    ${id_kh}    ${product_code_fbpos}     ${ten_lo}     ${so_luong_ban}
    Set test variable     ${ma_hd}     ${ma_hd}

Kiểm tra hóa đơn tạo thành công
    [Arguments]     ${ma_hd_kv}     ${id_kh}
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra mã hóa đơn/đơn hàng tạo thành công    ${ma_hd_kv}     ${id_kh}

Kiểm tra mã hóa đơn/đơn hàng tạo thành công
    [Arguments]    ${ma_hd_hoac_dh}     ${id_kh}
    ${resp}     Lấy danh sách giao lịch sử mua hàng facebook pos        ${id_kh}
    should be equal as strings    ${resp.json()['Data'][0]['Code']}     ${ma_hd_hoac_dh}

Kiểm tra thông tin hóa đơn trên MHQL
     [Arguments]     ${ma_hd_kv}       ${product_code}     ${input_tenlo}
     ${response}     Get thông tin hàng hóa trong hóa đơn       ${ma_hd_kv}
     ${product_id}   Get product id thr API            ${product_code}
     ${get_id_lo}    Get id lo tab Lo - HSD frm API    ${product_code}   ${input_tenlo}
     ${ProductId_ban}    get data from response json                ${response.json()}         $..Data..ProductId
     Should Be Equal As Strings     ${product_id}      ${ProductId_ban}
     ${id_lo_ban}        get data from response json                ${response.json()}         $..Data..ProductBatchExpireId
     should be equal as strings     ${get_id_lo}       ${id_lo_ban}
     ${so_luong}        get data from response json                 ${response.json()}         $..Data..Quantity
     Should Be Equal As Strings     ${so_luong_ban}    ${so_luong}

Kiểm tra thông tin hóa đơn nhiều dòng trên MHQL
     [Arguments]     ${ma_hd_kv}       ${product_code}     ${input_tenlo}
     ${response}     Get thông tin hàng hóa trong hóa đơn       ${ma_hd_kv}
     ${product_id}   Get product id thr API        ${product_code}
     ${get_id_lo}    Get id lo tab Lo - HSD frm API    ${product_code}   ${input_tenlo}
     ${ProductId_ban}     get value from json          ${response.json()}        $..Data..Product.Id
     ${ProductId_dong1}   set variable if     ${ProductId_ban}    ${ProductId_ban}[0]
     ${ProductId_dong2}   set variable if     ${ProductId_ban}    ${ProductId_ban}[1]
     Should Be Equal As Strings     ${product_id}      ${ProductId_dong1}
     Should Be Equal As Strings     ${product_id}      ${ProductId_dong2}
     ${id_lo_ban}        get value from json           ${response.json()}         $..Data..ProductBatchExpireId
     ${id_lo_ban_dong1}    set variable if    ${id_lo_ban}    ${id_lo_ban}[0]
     ${id_lo_ban_dong2}    set variable if    ${id_lo_ban}    ${id_lo_ban}[1]
     Should Be Equal As Strings     ${get_id_lo}       ${id_lo_ban_dong1}
     Should Be Equal As Strings     ${get_id_lo}       ${id_lo_ban_dong2}

Kiểm tra trạng thái đơn đặt hàng sau khi tạo hóa đơn
     [Arguments]    ${ma_dh}
     ${trang_thai_don}    Get trạng thái đơn đặt hàng       ${ma_dh}
     Should Be Equal As Strings     ${trang_thai_don}      Hoàn thành



