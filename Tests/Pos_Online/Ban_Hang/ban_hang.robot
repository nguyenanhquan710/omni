*** Settings ***
Resource           ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../Web/Pos_Online/Ban_hang_online/man_hinh_ban_hang.robot
Resource           ../../../Api/api_danhmuc_hanghoa.robot
Resource          ../../../Common/Lib/common_keywords.robot
Resource          ../../../Web/KiotViet/Hang_Hoa/danh_muc.robot
Resource          ../../../Common/Prepare/Hang_hoa/Sources/doitac.robot
Suite Setup        Get BearerToken as suite variable    admin
*** Variables ***
${popup_goi_y_tim_kiem}                        //div[@class="output-complete"]/ul
*** Test Cases ***
Tìm sản phẩm
    [Documentation]      - Check Chi tiết sản phẩm trong Danh sách kết quả tìm kiếm
                  ...    - Nhập tìm kiếm mã SP/ Tên SP đã bị xóa trên hệ thống
                  ...    - Nhập tìm kiếm mã SP/ Tên SP đã bị ngừng kinh doanh trên hệ thống
    [Tags]    dev   new
    Tạo hàng hoá tìm kiếm trên MHBH
    Đăng nhập quản lý trên Kiotviet                 ${web_url}          ${account}          ${password}
    Đi đến 'Bán hàng'
    Nhập tên hàng hoá cần tìm                                   Auto MHBH
    Kiểm tra DS HH trên popup gợi ý tìm kiếm     ${ten_hh}    ${ma_hh}
    # tìm sản phẩm ngừng KD
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá      ${ten_hh}
    Click Ngừng kinh doanh
    Đi đến 'Bán hàng'
    Nhập tên hàng hoá cần tìm                                    ${ma_hh}
    Thông báo gợi ý tìm kiếm                  Không tìm thấy kết quả nào phù hợp
    Xoá hàng hoá KV qua API                         ${ma_hh}
#    Tạo hàng hoá tìm kiếm trên MHBH
#    Đi đến 'Bán hàng'
#    Nhập tên hàng hoá cần tìm                        ${ten_hh}
#    Kiểm tra DS HH trên popup gợi ý tìm kiếm     ${ten_hh}    ${ma_hh}
#    Xoá hàng hoá KV qua API                         ${ma_hh}
#    Nhập tên hàng hoá cần tìm                                   Auto MHBH
#    Thông báo không gợi ý tìm kiếm                  Không tìm thấy kết quả nào phù hợp
    [Teardown]    run keywords     close browser
                  ...    AND    run keyword and ignore error      Xoá hàng hoá KV qua API     ${ma_hh}

Tìm khách hàng
    [Tags]
    Tạo KH qua API
    Đăng nhập quản lý trên Kiotviet                 ${web_url}          ${account}          ${password}
    Đi đến 'Bán hàng'
    Nhập tên KH vào ô tìm kiếm                      ${ma_kh}
    Kiểm tra popup gợi ý tìm kiếm KH                ${sdt}    ${ma_kh}
    #tìm khách hàng bị xoá khỏi hệ thống
    Xoá Kh đã tạo                                 ${sdt}
    Đi đến 'Bán hàng'
    Nhập tên KH vào ô tìm kiếm                      ${ma_kh}
    Thông báo gợi ý tìm kiếm                  Không tìm thấy kết quả nào phù hợp
    [Teardown]    run keywords     close browser
                  ...    AND    run keyword and ignore error      Xoá Kh đã tạo     ${sdt}

Check giảm giá hàng hóa
    [Tags]
    Kiểm tra HH đã được tạo     hhMHBH789
    Đăng nhập quản lý trên Kiotviet                 ${web_url}          ${account}          ${password}
    Đi đến 'Bán hàng'
    Tìm mặt hàng trên MHBH      ${ten_hh}
    #1. Tại popup giảm giá chọn giảm giá theo VNĐ, nhập giảm giá > Gía bán
    Nhập giảm giá sản phẩm VND              80000    # giá bán = 66k

test77e8
    Tạo hàng hoá tìm kiếm trên MHBH
*** Keywords ***
Check giá bán của hh sau khi giảm giá
    ${giam_gia}    wait element and get text      ${textbox_gia_ban}


Kiểm tra HH đã được tạo
    [Arguments]     ${ma_hh}
    ${get_pr_id_1}    ${ton_kho}    Get product ID    ${ma_hh}    ton_kho=yes
    run keyword if    '${get_pr_id_1}'=='0'    Tạo hàng hoá KV trên trang Danh mục qua API     ${ma_hh}     Hàng hoá trên MHBH auto 1    auto_test   66000    50000    9000
    run keyword if    ${ton_kho}<10     Xoá hàng hoá KV qua API    ${ma_hh}    AND    Tạo hàng hoá KV trên trang Danh mục qua API     ${ma_hh}     Hàng hoá trên MHBH auto 1    auto_test   66000    50000    9000
    set test variable      ${ma_hh}         ${ma_hh}
    set test variable      ${ten_hh}        Hàng hoá trên MHBH auto 1
    set test variable      ${gia_ban}       66000

Xoá Kh đã tạo
    [Arguments]     ${dien_thoai}
    Delete customer by phone number thr API    ${dien_thoai}

Nhập tên KH vào ô tìm kiếm
    [Arguments]    ${ten_kh_hang}
    wait element and input text     ${textbox_tim_kh}     ${ten_kh_hang}

Kiểm tra popup gợi ý tìm kiếm KH
    [Arguments]      ${sdt}    ${ma_kh}
    ${res}    Wait Element And Get Text    ${popup_goi_y_tim_kiem}
    Log    ${res}
    ${lght}    get line count    ${res}
    should contains    ${res}    ${ma_kh}   MHBN KH ${ma_kh}    ${sdt}

Tạo KH qua API
    ${ma_kh}        generate random string      6      [LETTERS][NUMBERS]
    ${sdt}          generate random string      8      [NUMBERS]
    set test variable                               ${ma_kh}        auto${ma_kh}
    set test variable                               ${sdt}          03${sdt}
    add customers    ${ma_kh}   MHBN KH ${ma_kh}    ${sdt}          1A Yết Kiêu

Nhập tên hàng hoá cần tìm
    [Documentation]          ĐỂ CHECK POPUP gợi ý kết quả tìm kiếm
    [Arguments]      ${ten_hang_hoa}
    wait element and input text     ${textbox_tim_mat_hang}    ${ten_hang_hoa}

Kiểm tra DS HH trên popup gợi ý tìm kiếm
    [Arguments]      ${ten_hh}    ${ma_hh}
    ${res}    Wait Element And Get Text    ${popup_goi_y_tim_kiem}
    Log    ${res}
    ${lght}    get line count    ${res}
    should contains    ${res}    Tồn:    Đặt NCC:    KH đặt:    ${ten_hh}    ${ma_hh}


Tạo hàng hoá tìm kiếm trên MHBH
    ${ma_hh}     generate random string      6      [LETTERS][NUMBERS]
    ${ten_hh}    generate random string      5      [LETTERS][NUMBERS]
    set test variable                               ${ma_hh}        auto${ma_hh}
    set test variable                               ${ten_hh}       Auto MHBH ${ten_hh}
    Tạo hàng hoá KV trên trang Danh mục qua API     ${ma_hh}        ${ten_hh}    auto_test    55555    22222    111
