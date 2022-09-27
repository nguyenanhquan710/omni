*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../../Web/KiotViet/Thiet_Lap/thiet_lap_cua_hang.robot
Resource           ../../../../Web/KiotViet/Hang_Hoa/danh_muc.robot
Resource           ../../../../Web/KiotViet/Hang_Hoa/thiet_lap_gia.robot
Resource           ../../../../API/api_sendo.robot
Resource           ../../../../Common/Lib/common_keywords.robot

Suite Setup        Login qua API
Suite Teardown     Close all browsers
Test Setup         Run keywords
                   ...     Check test run condition
                   ...     AND
                   ...     Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
Test Teardown      Run keywords
                   ...     Log skip test condition
                   ...     AND    close all browsers

*** Test Cases ***
[Sendo] Đồng bộ tồn kho trên Sendo
    [Tags]    omni  KOL-1628  sendo system  smoke   live  inventory
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Sendo
    Mở menu cập nhật kết nối sàn giao dịch                                  ${sendo_shop}
    Bật tính năng đồng bộ số lượng bán
    Tùy chỉnh cấu hình đồng bộ số lượng bán                                 Tồn kho - Đặt hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Chọn danh sách hàng liên kết theo tên shop                              ${sendo_shop}
    Liên kết hàng hóa đầu tiên trên Sendo với hàng hóa trên kiotviet        AUTOinventoryCaseSendo  AUTOinventoryCaseSendo
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                          AUTOinventoryCaseSendo
    Chọn cập nhật hàng hóa
    Thay đổi giá trị tồn kho
    Tính giá trị tồn kho không bao gồm hàng đẵ đặt                          AUTOinventoryCaseSendo
    Kiểm tra đồng bộ tồn kho trên Sendo thông qua API

[Sendo] Đồng bộ giá bán trên Sendo theo bảng giá chung
    [Tags]    omni  KOL-1629   sendo    system   smoke    live    price
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Sendo
    Mở menu cập nhật kết nối sàn giao dịch                                  ${sendo_shop}
    Bật tính năng đồng bộ giá bán
    Tùy chỉnh cấu hình đồng bộ giá bán                                      Bảng giá chung
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Mapping hàng hóa trên sàn                                               AUTOTLGBcaseSendo                   AUTOTLGBcaseSendo
    Lấy item id của sản phẩm                                                AUTOTLGBcaseSendo                   id_hang_hoa
    Mapping hàng hóa trên sàn                                               AUTOinventoryCaseSendo              AUTOinventoryCaseSendo
    Lấy item id của sản phẩm                                                AUTOinventoryCaseSendo              id_hang_hoa_2
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                          AUTOTLGBcaseSendo
    Chọn cập nhật hàng hóa
    Thay đổi giá bán tăng
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                          AUTOinventoryCaseSendo
    Chọn cập nhật hàng hóa
    Thay đổi giá bán giảm
    Kiểm tra đồng bộ giá trên Sendo thông qua API

[Sendo] Thay đổi bảng giá đồng bộ trên sendo
    [Tags]    omni    KOL-7634    sendo   system   live   dev    price
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Sendo
    Mở menu cập nhật kết nối sàn giao dịch                                  ${sendo_shop}
    Bật tính năng đồng bộ giá bán
    Tùy chỉnh cấu hình đồng bộ giá bán                                      AutoPricebook
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Chọn danh sách hàng liên kết theo tên shop                              ${sendo_shop}
    Liên kết hàng hóa đầu tiên trên sendo với hàng hóa trên kiotviet        AutoSyncPricebookSendo     AutoSyncPricebookSendo
    Đi đến 'Thiết lập giá'
    Xóa bộ lọc bảng giá                                                     Bảng giá chung
    Thêm bộ lọc bảng giá                                                    AutoPricebook
    Thêm mới hàng hóa vào bảng giá                                          AutoSyncPricebookSendo
    Mở thiết lập sửa bảng giá
    Thay đổi giá bán thay đổi theo VND
    Lấy giá bán mới                                                         AutoSyncPricebookSendo
    Kiểm tra đồng bộ giá theo thiết lập giá trên Sendo thông qua API

[Sendo] Thêm hàng hóa vào bảng giá thiết lập
    [Tags]    omni    KOL-7635    sendo   system   live   dev    price
    Đi đến 'Thiết lập giá'
    Xóa bộ lọc bảng giá                                                     Bảng giá chung
    Thêm bộ lọc bảng giá                                                    AutoPricebook
    Xóa hàng hóa trong bảng giá                                             AutoSyncPricebookSendo
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Sendo
    Mở menu cập nhật kết nối sàn giao dịch                                  ${sendo_shop}
    Bật tính năng đồng bộ giá bán
    Tùy chỉnh cấu hình đồng bộ giá bán                                      AutoPricebook
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Chọn danh sách hàng liên kết theo tên shop                              ${sendo_shop}
    Liên kết hàng hóa đầu tiên trên sendo với hàng hóa trên kiotviet        AutoSyncPricebookSendo     AutoSyncPricebookSendo
    Đi đến 'Thiết lập giá'
    Xóa bộ lọc bảng giá                                                     Bảng giá chung
    Thêm bộ lọc bảng giá                                                    AutoPricebook
    Mở thiết lập sửa bảng giá
    Thay đổi giá bán thay đổi theo VND
    Thêm mới hàng hóa vào bảng giá                                          AutoSyncPricebookSendo
    Lấy giá bán mới                                                         AutoSyncPricebookSendo
    Kiểm tra đồng bộ giá theo thiết lập giá trên Sendo thông qua API

[Sendo] Xóa hàng hóa khỏi bảng giá thiết lập
    [Tags]    omni    KOL-7637    sendo   system   live   dev    price
    Kiểm tra hàng hóa KV đã được tạo                                        AutoSendoOmni               AutoSyncPricebookSendo
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Sendo
    Mở menu cập nhật kết nối sàn giao dịch                                  ${sendo_shop}
    Bật tính năng đồng bộ giá bán
    Tùy chỉnh cấu hình đồng bộ giá bán                                      AutoPricebook
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Chọn danh sách hàng liên kết theo tên shop                              ${sendo_shop}
    Liên kết hàng hóa đầu tiên trên sendo với hàng hóa trên kiotviet        AutoSyncPricebookSendo     AutoSyncPricebookSendo
    Đi đến 'Thiết lập giá'
    Xóa bộ lọc bảng giá                                                     Bảng giá chung
    Thêm bộ lọc bảng giá                                                    AutoPricebook
    Xóa hàng hóa trong bảng giá                                             AutoSyncPricebookSendo
    Kiểm tra hàng hóa đã đồng bộ                                            AutoSendoOmni
    Lấy giá của hàng hóa trên sàn tmdt
    Mở thiết lập sửa bảng giá
    Thay đổi giá bán thay đổi theo VND
    Kiểm tra giá của hàng hóa không đồng bộ lên sàn
    
*** Keywords ***
Xóa liên kết 1 hàng hóa của kiotviet với tất cả hàng hóa trên sàn
    [Arguments]    ${ten_hang_hoa_kv}
    Tìm kiếm hàng hóa trên kiotviet                                         ${ten_hang_hoa_kv}
    Xóa tất cả liên kết hàng hóa kiotviet đã liên kết
    Đóng menu danh sách hàng liên kết

Liên kết hàng hóa đầu tiên trên Sendo với hàng hóa trên kiotviet
    [Arguments]    ${hang_sendo}   ${hang_kv}
    Tìm kiếm hàng hóa trên sàn  ${hang_sendo}
    ${ten_hang_hoa}             Lấy tên hàng hóa đầu tiên
    ${id_hang_hoa}              Lấy seller SKU hàng hóa đầu tiên
    ${id_hang_hoa}              remove string using regexp    ${id_hang_hoa}    ID.\\s
    ${seller_sku_hang_hoa}      Lấy seller SKU hàng hóa đầu tiên
    set test variable    ${ten_hang_hoa}          ${ten_hang_hoa}
    set test variable    ${id_hang_hoa}           ${id_hang_hoa}
    set test variable    ${seller_sku_hang_hoa}   ${seller_sku_hang_hoa}
    Liên kết hàng hóa với sản phẩm trên kiotviet     ${ten_hang_hoa}     ${hang_kv}
    Đóng menu danh sách hàng liên kết

Liên kết hàng hóa thứ 2 trên Sendo với hàng hóa trên kiotviet
    [Arguments]    ${hang_sendo}   ${hang_kv}
    Tìm kiếm hàng hóa trên sàn  ${hang_sendo}
    ${ten_hang_hoa}             Lấy tên hàng hóa đầu tiên
    ${id_hang_hoa}              Lấy seller SKU hàng hóa đầu tiên
    ${seller_sku_hang_hoa}      Lấy seller SKU hàng hóa đầu tiên
    ${id_hang_hoa}              remove string using regexp    ${id_hang_hoa}    ID.\\s
    set test variable           ${ten_hang_hoa_2}   ${ten_hang_hoa}
    set test variable           ${id_hang_hoa_2}   ${id_hang_hoa}
    set test variable           ${seller_sku_hang_hoa_2}   ${seller_sku_hang_hoa}
    Liên kết hàng hóa với sản phẩm trên kiotviet     ${ten_hang_hoa_2}     ${hang_kv}
    Đóng menu danh sách hàng liên kết

Thay đổi giá trị tồn kho
    ${so_luong}  Lấy giá trị tồn kho
    ${so_luong}    Evaluate    ${so_luong}+1
    set test variable   ${so_luong}     ${so_luong}
    Nhập giá trị tồn kho    ${so_luong}
    Lưu thay đổi hàng hóa

Thay đổi giá bán tăng
    ${gia_ban}  Lấy giá bán
    ${gia_ban}  replace string    ${gia_ban}    ,   ${EMPTY}
    ${gia_ban}    Evaluate    ${gia_ban}+1000
    set test variable    ${gia_ban_tang}     ${gia_ban}
    Nhập giá bán    ${gia_ban_tang}
    Lưu thay đổi hàng hóa

Thay đổi giá bán giảm
    ${gia_ban}  Lấy giá bán
    ${gia_ban}  replace string    ${gia_ban}    ,   ${EMPTY}
    ${gia_ban}    Evaluate    ${gia_ban}-1
    set test variable    ${gia_ban_giam}     ${gia_ban}
    Nhập giá bán    ${gia_ban_giam}
    Lưu thay đổi hàng hóa

Tính giá trị tồn kho không bao gồm hàng đẵ đặt
    [Arguments]    ${hang_kv}
    ${so_luong_KH_dat}  Lấy giá trị hàng hóa KH đặt     ${hang_kv}
    ${so_luong}   Evaluate    ${so_luong}-${so_luong_KH_dat}
    run keyword if    ${so_luong}<0   evaluate    ${so_luong}   0
    set test variable   ${so_luong}     ${so_luong}

Kiểm tra đồng bộ tồn kho trên Sendo thông qua API
    FOR     ${i}    IN RANGE    ${retry}
        sleep   ${retry_interval}
        ${response}     Get item information via Sendo api     ${id_hang_hoa}
        log    ${response.json()}
        ${result}    ${return}  run keyword and ignore error    should be equal as numbers     ${response.json()['result']['stock_quantity']}   ${so_luong}
        exit for loop if    '${result}'=='PASS'
    END
    run keyword if    '${result}'=='FAIL'   should be equal as numbers    ${response.json()['result']['stock_quantity']}   ${so_luong}

Kiểm tra đồng bộ giá trên Sendo thông qua API
    FOR     ${i}    IN RANGE    ${retry}
        sleep   ${retry_interval}
        ${response}     Get item information via sendo api     ${id_hang_hoa}
        ${result}    ${return}  run keyword and ignore error    should be equal as numbers     ${response.json()['result']['price']}  ${gia_ban_tang}
        exit for loop if    '${result}'=='PASS'
    END
    run keyword if    '${result}'=='FAIL'   should be equal as numbers  ${response.json()['result']['price']}  ${gia_ban_tang}
    FOR     ${i}    IN RANGE    ${retry}
        sleep   ${retry_interval}
        ${response2}     Get item information via Sendo api     ${id_hang_hoa_2}
        ${result2}  ${return}   run keyword and ignore error    should be equal as numbers     ${response2.json()['result']['price']}  ${gia_ban_giam}
        exit for loop if    '${result2}'=='PASS'
    END
    run keyword if    '${result2}'=='FAIL'   should be equal as numbers   ${response2.json()['result']['price']}  ${gia_ban_giam}

Thay đổi giá bán thay đổi theo VND
    Mở tab thiết lập nâng cao
    ${thay_doi}     generate random string      5   123456789
    Thiết lập giá bán tăng theo bảng giá        Giá vốn     ${thay_doi}
    Lưu thiết lập sửa bảng giá

Lấy giá bán mới
    [Arguments]    ${ten_hang_hoa}
    ${gia_moi}  Lấy giá đồng bộ                 ${ten_hang_hoa}
    ${gia_moi}  replace string                  ${gia_moi}    ,   ${EMPTY}
    set test variable                           ${gia_moi}     ${gia_moi}

Kiểm tra đồng bộ giá theo thiết lập giá trên Sendo thông qua API
    FOR     ${i}    IN RANGE    ${retry}
        sleep   ${retry_interval}
        ${response}     Get item information via sendo api     ${id_hang_hoa}
        ${result}    ${return}  run keyword and ignore error    should be equal as numbers     ${response.json()['result']['price']}  ${gia_moi}
        exit for loop if    '${result}'=='PASS'
    END
    run keyword if    '${result}'=='FAIL'   should be equal as numbers   ${response.json()['result']['price']}  ${gia_moi}

Lấy giá của hàng hóa trên sàn tmdt
    ${response}     Get item information via sendo api     ${id_hang_hoa}
    set test variable    ${gia_cu}     ${response.json()['result']['price']}

Kiểm tra giá của hàng hóa không đồng bộ lên sàn
    sleep    60s
    ${response}     Get item information via sendo api     ${id_hang_hoa}
    should be equal      ${gia_cu}     ${response.json()['result']['price']}

Mapping hàng hóa trên sàn
    [Arguments]    ${ma_sku_sendo}      ${ma_sp_kv}
    Run keyword and ignore error           wait until keyword succeeds    2x    5s      Delete product mapping Sendo thr API            ${sendo_shop}   ${ma_sku_sendo}
    Mapping product with sendo thr API     ${sendo_shop}   ${ma_sku_sendo}  ${ma_sp_kv}

Lấy item id của sản phẩm
    [Arguments]    ${ma_sp_kv}   ${ten_bien}=test_variable  ${sendo_shop}=${sendo_shop}
    ${id_sp_sendo}  Get item id in Sendo by product code thr API     ${sendo_shop}   ${ma_sp_kv}
    set test variable    ${${ten_bien}}      ${id_sp_sendo}

Login qua API
    Get BearerToken as suite variable    admin
    Lấy access token của sàn     sendo
    ${channel_id}   Get Sendo channel id thr API    ${sendo_shop}
    set suite variable    ${channel_id}     ${channel_id}

Kiểm tra hàng hóa đã đồng bộ
    [Arguments]    ${ma_hh_KV}
    wait until keyword succeeds    ${retry}x    ${retry_interval}       Kiểm tra hàng hóa mapping đã đồng bộ giá    ${ma_hh_KV}

Kiểm tra hàng hóa mapping đã đồng bộ giá
    [Arguments]    ${ma_hh_KV}
    ${item_id}          Get item id in Sendo by product code thr API    ${sendo_shop}   ${ma_hh_KV}
    ${product_info}     Get list product infor thr API          ${ma_hh_KV}
    ${response}         Get item information via sendo api       ${item_id}
    should be equal as numbers   ${response.json()['result']['price']}    ${product_info[3]}