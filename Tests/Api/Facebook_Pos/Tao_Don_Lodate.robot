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
    [Tags]      KOL-18898        fb-pos-api
    Kiểm tra hàng hóa lodate KV đã được tạo      ${product_code_fbpos}    ${product_code_fbpos}        ${ten_lo}
    ${id_kh}    Thêm mới thông tin khách hàng trên facebook pos              ${page_fb_1}
    ${ma_hd}    Tạo hóa đơn lodate trên facebook pos       ${page_fb_1}    ${id_kh}    ${product_code_fbpos}     ${ten_lo}     ${so_luong_ban}
    Kiểm tra hóa đơn tạo thành công                        ${ma_hd}        ${id_kh}
    Kiểm tra thông tin hóa đơn trên MHQL                   ${ma_hd}        ${product_code_fbpos}     ${ten_lo}

Tạo đơn với hàng lô date có nhiều dòng
    [Tags]      KOL-18896        fb-pos-api
    Kiểm tra hàng hóa lodate KV đã được tạo      ${product_code_fbpos}    ${product_code_fbpos}        ${ten_lo}
    ${id_kh}    Thêm mới thông tin khách hàng trên facebook pos            ${page_fb_1}
    ${ma_hd}    Tạo hóa đơn lodate có nhiều dòng trên facebook pos         ${page_fb_1}    ${id_kh}    ${product_code_fbpos}     ${ten_lo}     ${so_luong_ban}
    Kiểm tra hóa đơn tạo thành công        ${ma_hd}        ${id_kh}
    Kiểm tra thông tin hóa đơn nhiều dòng trên MHQL        ${ma_hd}        ${product_code_fbpos}     ${ten_lo}

Tạo đơn hàng lô date với số lượng bán > số lượng lô tồn
    [Tags]      KOL-18899        fb-pos-api
    Kiểm tra hàng hóa lodate KV đã được tạo      ${product_code_fbpos}    ${product_code_fbpos}        ${ten_lo}
    ${id_kh}    Thêm mới thông tin khách hàng trên facebook pos           ${page_fb_1}
    ${ma_hd}    Tạo hóa đơn lodate với tồn kho > tồn hiển tại trên facebook pos       ${page_fb_1}    ${id_kh}    ${product_code_fbpos}     ${ten_lo}     ${so_luong_ban}

*** Keywords ***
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

Tạo hóa đơn lodate với tồn kho > tồn hiển tại trên facebook pos
    [Arguments]      ${ten_page}      ${id_kh}    ${product_code}     ${input_tenlo}     ${so_luong}
    ${ton_kho_lo}      Get Onhand Lot in tab Lo - HSD frm API        ${product_code}    ${input_tenlo}
    ${so_luong_ban}     Evaluate     ${ton_kho_lo}+1
    Tạo hóa đơn lodate trên facebook pos      ${page_fb_1}    ${id_kh}    ${product_code_fbpos}     ${ten_lo}     ${so_luong_ban}



