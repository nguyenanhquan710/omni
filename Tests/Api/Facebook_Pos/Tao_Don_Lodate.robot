*** Settings ***
Resource           ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../Api/Pos_Online/api_facebook_pos.robot
Resource           ../../../Api/api_don_hang_facebook_pos.robot

Suite Setup       Get BearerToken as suite variable      admin

*** Variables ***
${product_code_fbpos}       AutoFBPosProductLodate
${page_fb_1}                Thời trang công sở
${ten_lo}                   ABC

*** Test Cases ***
Tạo đơn với hàng lô date có 1 dòng
    [Tags]      KOL-18898        fb-pos-api
    Kiểm tra hàng hóa lodate KV đã được tạo      ${product_code_fbpos}    ${product_code_fbpos}        ${ten_lo}
    ${id_kh}    Thêm mới thông tin khách hàng trên facebook pos              ${page_fb_1}
    ${ma_hd}    Tạo hóa đơn lodate với thông tin khách hàng trên facebook pos      ${page_fb_1}    ${id_kh}    ${product_code_fbpos}     ${ten_lo}
    Kiểm tra hóa đơn tạo thành công                                                ${ma_hd}        ${id_kh}

*** Keywords ***
Kiểm tra hóa đơn tạo thành công
    [Arguments]     ${ma_hd_kv}     ${id_kh}
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra mã hóa đơn/đơn hàng tạo thành công    ${ma_hd_kv}     ${id_kh}

Kiểm tra mã hóa đơn/đơn hàng tạo thành công
    [Arguments]    ${ma_hd_hoac_dh}     ${id_kh}
    ${resp}     Lấy danh sách giao lịch sử mua hàng facebook pos        ${id_kh}
    should be equal as strings    ${resp.json()['Data'][0]['Code']}     ${ma_hd_hoac_dh}

Kiểm tra thông tin hóa đơn trên MHQL