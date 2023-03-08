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
    ${ma_dh}    Tạo hóa đơn lodate với thông tin khách hàng trên facebook pos      ${page_fb_1}    ${id_kh}    ${product_code_fbpos}     ${ten_lo}
