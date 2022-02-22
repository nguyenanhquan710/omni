*** Settings ***
Resource           ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../Web/Free_Line/Hang_Hoa/danh_muc.robot
Resource           ../../../Api/Free_Line/api_hang_hoa.robot
Resource           ../../../Common/Lib/common_keywords.robot

Suite Setup        Get BearerToken as suite variable    admin
*** Variables ***
${labe_gia_ban}                     //label[.='Giá bán:']/following-sibling::div
${label_gia_von}                    //label[.='Giá vốn:']/following-sibling::div
${label_ton_kho}                    (//td[@role="gridcell"])[6]
${label_ten_hh}                     //h3[@class="title ng-binding"]
${textbox_search_nhom_hang}         (//input[@class="k-textbox"])[6]
${table_hh_thuoc_tinh}              //*[@id="tblAttribute"]/div[1]/table/tbody
${table_hang_tt}                    (//tbody)[2]//tr[contains(@class,'k-master-row ng-scope')]
${ten_hinh_anh}                      hinh-anh-hoat-hinh.jpg
${drop_menu_dvt}                     (//ul[@class="dropdown-menu"])[2]
*** Test Cases ***
Tạo hàng hóa thường với thông tin hợp lệ
    [Documentation]     1. Tạo được hàng hóa với thông tin hợp lệ
    [Tags]     auto_free     dev    new
    Đăng nhập quản lý trên Kiotviet                                             ${web_url}    ${account}    ${password}
    Đi đến 'Danh mục'
    Click button Thêm mới
    Tạo hàng hoá với from thêm hàng hoá thường
    Lưu hàng hoá vừa tạo
    Kiểm tra message thông báo thành công                                       Hàng hóa đã được tạo thành công
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                              ${ten_hang}
    Kiểm tra thông tin hàng hoá    ${ma_hang}     ${ten_hang}    ${nhom_hang}    ${thuong_hieu}    ${gia_ban}    ${gia_von}    ${ton_kho}    ${mo_ta}
    Xoá hàng hoá vừa tạo
    [Teardown]     close browser

Tạo hàng hoá thường với mã hàng chứa kí tự đặc biệt
    [Documentation]     1. Tạo được hàng hóa với thông tin hợp lệ
    [Tags]     auto_free     dev    new
    Đăng nhập quản lý trên Kiotviet                                             ${web_url}    ${account}    ${password}
    Đi đến 'Danh mục'
    Click button Thêm mới
    Tạo hàng hoá với from thêm hàng hoá thường                                  ~!#$%^&*
    Lưu hàng hoá chứa kí tự đặc biệt
    Kiểm tra message thông báo thành công                                        Hàng hóa đã được tạo thành công
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                              ${ten_hang}
    Kiểm tra thông tin hàng hoá    ${ma_hang}     ${ten_hang}    ${nhom_hang}    ${thuong_hieu}    ${gia_ban}    ${gia_von}    ${ton_kho}     ${mo_ta}
    Xoá hàng hoá vừa tạo
    [Teardown]     close browser

Tạo hàng hoá thường với mã hàng đã tồn tại
    [Documentation]     1. Tạo được hàng hóa với thông tin hợp lệ
    [Tags]     auto_free     dev    new
    Kiểm tra mã hàng hoá đã tồn tại     SP000011
    Đăng nhập quản lý trên Kiotviet                                             ${web_url}    ${account}    ${password}
    Đi đến 'Danh mục'
    Click button Thêm mới
    Tạo hàng hoá với from thêm hàng hoá thường                                  SP000011
    Lưu hàng hoá vừa tạo
    Kiểm tra message thông báo lỗi                                              ${ma_hang} đã tồn tại
    [Teardown]     close browser

Kiểm tra các trường bắt buộc của hàng hoá
    [Tags]     auto_free     dev    new
    [Setup]     set selenium speed     0.2s
    Đăng nhập quản lý trên Kiotviet                                             ${web_url}    ${account}    ${password}
    Đi đến 'Danh mục'
    Click button Thêm mới
    Tạo mã hàng 45 kí tự
    Nhập mã hàng hoá                                                            ${ma_hh_45}
    #CASE 1 bỏ trống tên hh
    Lưu hàng hoá vừa tạo
    Kiểm tra message thông báo lỗi                                              Vui lòng nhập Tên hàng trước khi lưu
    #case 2: tên toàn khoảng trăng
    Nhập tên hàng hoá                                                           ${SPACE}${SPACE}${SPACE}${SPACE}${SPACE}
    Lưu hàng hoá vừa tạo
    Kiểm tra message thông báo lỗi                                              Vui lòng nhập Tên hàng trước khi lưu
    Tạo tên hàng hoá 280 kí tự
    nhập tên hàng hoá                                                           ${ten_hh_280}
    #kiểm tra bỏ lựa chọn nhóm hàn
    Lưu hàng hoá vừa tạo
    Kiểm tra message thông báo lỗi                                              Vui lòng chọn Nhóm hàng hóa.
    chọn nhóm hàng hoá                                                          auto_test
    #nhập giá vốn > 13 số
    Tạo giá vốn 15 kí tự số
    nhập giá vốn                                                                ${gia_von_15}
    #nhập giá bán > 13 kí tự
    Tạo giá bán 15 kí tự số
    Nhập giá bán                                                                ${gia_ban_15}
    #KIỂM TRA tồn kho
    Tạo tồn kho 15 kí tự số
    Nhập giá trị tồn kho                                                        ${ton_kho_15}
    Lưu hàng hoá vừa tạo
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                              ${ma_hh}
    Kiểm tra thông tin hàng hoá với các trường đặc biệt                         ${ma_hh}    ${ten_hh}    ${gia_ban}    ${gia_von}    ${ton_kho}     #giá bán, giá vốn, tồn kho hiển thị đủ 13 số, tên hh đủ 255 kí tự
    Xoá hàng hoá vừa tạo
    [Teardown]     close browser

Cập nhật các trường không hợp lệ hàng hoá
    [Tags]     auto_free     dev    new
    [Setup]     set selenium speed     0.3s
    Kiểm tra mã hàng hoá đã tồn tại                                             SP000005
    Đăng nhập quản lý trên Kiotviet                                             ${web_url}    ${account}    ${password}
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                              SP000005     #Bộ mỹ phẩm Clinique Men
    Click button Cập nhật hh
    Nhập mã hàng hoá                                                            SP000005 cập nhật hh
    Nhập tên hàng hoá                                                           Auto cập nhật hh
    nhập giá vốn                                                                5000
    Nhập giá bán                                                                10000
    nhập giá trị tồn kho                                                        11
    Lưu hàng hoá vừa tạo
    Đồng ý mã hàng chứa kí tự đặc biệt
    Kiểm tra message thông báo thành công                                       Cập nhật dữ liệu thành công
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                              SP000005 cập nhật hh
    Kiểm tra thông tin hàng hoá với các trường đặc biệt                         SP000005 cập nhật hh     Auto cập nhật hh    10000    5000    11     #giá bán, giá vốn, tồn kho hiển thị đủ 13 số, tên hh đủ 255 kí tự
    Click button Cập nhật hh
    Nhập mã hàng hoá                                                            SP000005
    Nhập tên hàng hoá                                                           Bộ mỹ phẩm Clinique Men
    nhập giá vốn                                                                0
    Nhập giá bán                                                                0
    nhập giá trị tồn kho                                                        0
    Lưu hàng hoá vừa tạo
    Kiểm tra message thông báo thành công                                       Cập nhật dữ liệu thành công
    [Teardown]     close browser

Kiểm tra tạo nhóm hàng mới
#    [Tags]     auto_free     dev    new
    Đăng nhập quản lý trên Kiotviet                                             ${web_url}    ${account}    ${password}
    Đi đến 'Danh mục'
    Click button Thêm mới
    #kiểm tra giá trị mã hh mặc định
    nhập tên hàng hoá                                   Auto test abc1
    #case để trống tên nhóm hàng
    Tạo nhóm hàng hoá mới                               ${EMPTY}
    Kiểm tra message thông báo lỗi                      Vui lòng nhập tên nhóm hàng trước khi lưu
    #để tên toàn khoảng trắng
    Điền tên nhóm hh mới                                ${SPACE} ${SPACE} ${SPACE} ${SPACE}
    Lưu tên nhóm hàng mới
    Kiểm tra message thông báo lỗi                      Vui lòng nhập tên nhóm hàng trước khi lưu
    Điền tên nhóm hh mới                                auto_test
    Lưu tên nhóm hàng mới
    Kiểm tra message thông báo lỗi                      Nhóm hàng: auto_test đã tồn tại
    Tạo tên nhóm hàng 260 kí tự
    Điền tên nhóm hh mới                                ${ten_nhom_260}
    Lưu tên nhóm hàng mới
    Kiểm tra message thông báo thành công                Cập nhật dữ liệu thành công
    Tạo nhóm hàng hoá mới                                !~@#$%^& AUTO 41
    Kiểm tra message thông báo thành công                Cập nhật dữ liệu thành công
    Đóng popup tạo hàng hoá
    [Teardown]     close browser

Tạo hàng hoá có thuộc tính
    [Tags]     auto_free     dev    new
    Đăng nhập quản lý trên Kiotviet                                             ${web_url}    ${account}    ${password}
    Đi đến 'Danh mục'
    Click button Thêm mới
    Tạo hàng hoá với from thêm hàng hoá thường
    Click thêm Thuộc tính
    Chọn Thuộc tính và nhập giá trị                                             AUTO TT 1       Tím       Đỏ
    Lưu hàng hoá vừa tạo
    Đồng ý lưu ảnh cho hh cùng loại
    Kiểm tra message thông báo thành công                                       Hàng hóa đã được tạo thành công
    tìm kiếm hàng hoá trên trang danh mục hàng hoá                              ${ten_hang}
    Kiểm tra kết quả tìm kiếm hàng Thuộc tính                                   ${ten_hang} - Tím       ${ten_hang} - Đỏ
    Kiểm tra thông tin hàng hoá thuộc tính                                      ${nhom_hang}    ${thuong_hieu}    ${gia_ban}    ${gia_von}    202
    [Teardown]     close browser

Tạo hàng hoá có đơn vị tính
    [Tags]     auto_free     dev    new
    Đăng nhập quản lý trên Kiotviet                                    ${web_url}    ${account}    ${password}
    Đi đến 'Danh mục'
    Click button Thêm mới
    Tạo hàng hoá với from thêm hàng hoá thường
    Click thêm đơn vị tính
    Nhập tên đơn vị cơ bản                                              Thùng
    Thêm đơn vị
    Nhập tên đơn vị                                                     Chai
    Nhập giá trị quy đổi                                                8
    Lưu hàng hoá vừa tạo
    Kiểm tra message thông báo thành công                                       Hàng hóa đã được tạo thành công
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá      ${ten_hang}
    Kiểm tra thông tin hàng hoá    ${ma_hang}     ${ten_hang}    ${nhom_hang}    ${thuong_hieu}    ${gia_ban}    ${gia_von}    ${ton_kho}     ${mo_ta}
    Kiểm tra thông tin đơn vị tính vừa tạo     Thùng    Chai
    [Teardown]     close browser

Kiểm tra tạo nhóm hàng tối đa
#    [Tags]     auto_free     dev    new
    Đăng nhập quản lý trên Kiotviet                                             ${web_url}    ${account}    ${password}
    Đi đến 'Danh mục'
    Click button Thêm mới
    #kiểm tra giá trị mã hh mặc định
    nhập tên hàng hoá                                   Auto test abc1
    #case để trống tên nhóm hàng
    Tạo nhóm hàng hoá mới                               Nhóm ông 1
    Tạo nhóm hàng hoá mới       Nhóm cha 1   Nhóm ông 1

Kiểm tra API hàng hoá
    Tạo hàng hoá thường KV qua API Free line    HUDVAG   ABCHD HF    auto_test    1400    5000    12
#    Tạo hàng hoá KV trên trang Danh mục qua API    1235f46    hshjdkbg hshfb    auto_test    1400    5000    12
#    Tạo hh KV test

test2563
    Tạo directory path cho ảnh    ${ten_hinh_anh}
*** Keywords ***
Tạo directory path cho ảnh
    [Arguments]    ${ten_hinh_anh}
    ${image_dir_path}  normalize path    ${CURDIR}../../../../Resources/Environment_Data/Image_Data/${ten_hinh_anh}
    set test variable     ${image_dir_path}     ${image_dir_path}

Kiểm tra thông tin đơn vị tính vừa tạo
    [Arguments]     ${dvt}    ${dv_co_ban}
    wait element and click      //button[contains(text(),'${dvt}')]
    ${check}    wait element and get text    ${drop_menu_dvt}
    should contain     ${check}    ${dv_co_ban}

Kiểm tra kết quả tìm kiếm hàng Thuộc tính
    [Arguments]     @{check_list}
    ${text_res}    wait element and get text    ${table_hh_thuoc_tinh}
    should contains    ${text_res}    @{check_list}

Kiểm tra thông tin hàng hoá thuộc tính
    [Arguments]      ${nhom_hh}    ${thuong_hieu}    ${gia_ban}    ${gia_von}     ${ton_kho}
    ${sl}   get element count      ${table_hang_tt}
    FOR    ${i}    IN RANGE    ${sl}
        ${i}    evaluate      ${i}+1
        wait element and click      (${table_hang_tt})[${i}]
        wait until page finish loading
        ${gia_ban}    format_vnd_price    ${gia_ban}
        ${gia_von}    format_vnd_price    ${gia_von}
        page should contain element     (//div[text()='${nhom_hh}'])[${i}]
        page should contain element     (//div[text()='${thuong_hieu}'])[${i}]
        page should contain element     (//div[text()='${gia_ban}'])[${i}]
        page should contain element     (//div[text()='${gia_von}'])[${i}]
        page should contain element     (//td[text()='${ton_kho}'])[${i}]
        xoá hàng hoá vừa tạo
    END
Đồng ý lưu ảnh cho hh cùng loại
    Đồng ý mã hàng chứa kí tự đặc biệt

Tạo tên nhóm hàng 260 kí tự
    ${ten_nhom_260}     generate random string      260    [LETTERS][NUMBERS]
    ${ten_nhom_hh}    get substring    ${ten_nhom_260}    0    255
    set test variable      ${ten_nhom_260}     ${ten_nhom_260}
    set test variable      ${ten_nhom_hh}     ${ten_nhom_hh}

Kiểm tra mã hàng hoá đã tồn tại
    [Arguments]     ${ma_hh}
    ${check}    run keyword and return status      Get product ID HH Free line      ${ma_hh}
    run keyword if    '${check}'=='False'     Tạo hàng hoá thường KV qua API Free line    ${ma_hh}    ten sp test trùng mã hàng    auto_test    10000    20000    20

Kiểm tra thông tin hàng hoá với các trường đặc biệt
    [Arguments]     ${ma_hh}    ${ten_hh}    ${gia_ban}    ${gia_von}    ${ton_kho}
    ${ten_hh_255}     wait element and get text    ${label_ten_hh}
    should be equal as strings     ${ten_hh}     ${ten_hh_255}
    page should contain element     //strong[text()='${ma_hh}']    #mã hh mặc định
    @{check_list}     create list      ${labe_gia_ban}    ${label_gia_von}     ${label_ton_kho}
    @{type}     create list      ${gia_ban}    ${gia_von}      ${ton_kho}
    FOR    ${i}    ${j}    IN ZIP    ${check_list}    ${type}
        ${check_num}     wait element and get text       ${i}
        ${j}    format vnd price     ${j}
        should be equal as strings      ${j}    ${check_num}
    END

Xoá tên hàng hoá đã nhập
    input text    ${textbox_ten_hang}    ${EMPTY}

Tạo mã hàng 45 kí tự
    ${ma_hh_45}     generate random string      45    [LETTERS][NUMBERS]
    ${ma_hh_40}     get substring    ${ma_hh_45}    0    40
    set test variable      ${ma_hh_45}     ${ma_hh_45}
    set test variable      ${ma_hh}     ${ma_hh_40}

Tạo tồn kho 15 kí tự số
    ${ton_kho_15}     generate random string      15    [NUMBERS]
    ${ton_kho}    get substring    ${ton_kho_15}    0    13
    set test variable      ${ton_kho_15}     ${ton_kho_15}
    set test variable      ${ton_kho}     ${ton_kho}

Tạo giá vốn 15 kí tự số
    ${gia_von_15}     generate random string      15    [NUMBERS]
    ${gia_von}    get substring    ${gia_von_15}    0    13
    set test variable      ${gia_von_15}     ${gia_von_15}
    set test variable      ${gia_von}     ${gia_von}

Tạo giá bán 15 kí tự số
    ${gia_ban_15}     generate random string      15    [NUMBERS]
    ${gia_ban}    get substring    ${gia_ban_15}    0    13
    set test variable      ${gia_ban_15}     ${gia_ban_15}
    set test variable      ${gia_ban}     ${gia_ban}

Tạo tên hàng hoá 280 kí tự
    ${ten_hh_280}     generate random string      280    [LETTERS][NUMBERS]
    ${ten_hh}    get substring    ${ten_hh_280}    0    255
    set test variable      ${ten_hh_280}     ${ten_hh_280}
    set test variable      ${ten_hh}     ${ten_hh}

Tạo hàng hoá với from thêm hàng hoá thường
    [Arguments]    ${special_code}=no
    ${ma_hang_raw}      generate random string      6    [LETTERS][NUMBERS]
    ${ma_hang}      set variable if      '${special_code}'!='no'      ${special_code}      ${ma_hang_raw}
    set test variable      ${ma_hang}     ${ma_hang}
    set test variable      ${ten_hang}      Auto free line goods ${ma_hang}
    set test variable      ${nhom_hang}      auto_test
    set test variable      ${thuong_hieu}     auto
    set test variable      ${gia_ban}     10000
    set test variable      ${gia_von}     50000
    set test variable      ${ton_kho}     101
    set selenium speed      0.1s
    Nhập mã hàng hoá     ${ma_hang}
    Nhập tên hàng hoá    ${ten_hang}
    Chọn nhóm hàng hoá    ${nhom_hang}
    Chọn thương hiệu     ${thuong_hieu}
    Tạo directory path cho ảnh     ${ten_hinh_anh}
    upload ảnh hàng hoá      ${image_dir_path}
    Nhập giá vốn     10000
    nhập giá bán     ${gia_von}
    nhập giá trị tồn kho     ${ton_kho}
    Click thêm mô tả chi tiết cho hh
    set test variable      ${mo_ta}    Đây là mô tả cho hàng hoá ${ten_hang} có mã hàng là ${ma_hang}
    Nhập nội dung mô tả         ${mo_ta}

Lưu hàng hoá chứa kí tự đặc biệt
    Lưu hàng hoá vừa tạo
    Đồng ý mã hàng chứa kí tự đặc biệt


