*** Settings ***
Resource                        ../../../../../Tests/Api/Pos_Online/Tiktok/tao_don_dat_hang_kw.robot
Resource                        ../../../../../Api/Pos_Online/api_thong_bao.robot
Resource                        ../../../../../Common/Lib/common_keywords.robot
Suite Setup         Login qua API


*** Variables ***
${ma_hh_kv}                     taodhtiktok473re3r1
${ten_hh_kv}                    taodhtiktok473re3r1 Tạo đơn đặt hàng sàn tiktok
@{list_sku_san_pham}            SP9555557636

*** Test Cases ***
Check thông báo hiển thị ở app
    [Tags]    KOL-17540   smoke    system    mobile-api    pro    dev
    Kiểm tra hàng hóa KV đã được tạo                                        ${ma_hh_kv}     ${ten_hh_kv}
    Lấy thông tin cấu hình thiết lập                                        tiktok
    Bật đồng bộ tồn                                                         tiktok       1
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok                ${tiktok_shop}     ${list_sku_san_pham}[0]     ${ma_hh_kv}
    Tạo đơn đặt hàng Tiktok                                                 ${list_sku_san_pham}
    Cập nhật đơn đặt hàng tiktok qua API                                    ${list_sku_san_pham}    ${tiktok_shop}          ${order_id}     order_status=112
    Call webhook tiktok                                                     ${order_id}             ${tiktok_shop}
    Kiểm tra đơn hàng tiktok trong DS đã xử lý                              ${order_id}
    Tạo đơn trả hàng hoàn tiền sàn Tiktok                                   ${order_id}             1
    Kiểm tra hiển thị thông báo có đơn trả hàng hoàn tiền ở app             ${reverse_order_id}

Check Title thông báo
    [Tags]    KOL-17545   smoke    system    mobile-api    pro    dev
    Kiểm tra title thông báo trên app

Check Message khi có >2 yêu cầu
#    [Tags]    KOL-17547   smoke    system    mobile-api    pro    dev
    Kiểm tra hàng hóa KV đã được tạo                                        ${ma_hh_kv}     ${ten_hh_kv}
    Lấy thông tin cấu hình thiết lập                                        tiktok
    Bật đồng bộ tồn                                                         tiktok       1
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok                ${tiktok_shop}     ${list_sku_san_pham}[0]     ${ma_hh_kv}

    Tạo đơn đặt hàng Tiktok                                                 ${list_sku_san_pham}
    Cập nhật đơn đặt hàng tiktok qua API                                    ${list_sku_san_pham}    ${tiktok_shop}          ${order_id}     order_status=112
    Call webhook tiktok                                                     ${order_id}             ${tiktok_shop}
    Tạo biến thứ tự cho đơn hàng tiktok                                     1                       ${order_id}

    Tạo đơn đặt hàng Tiktok                                                 ${list_sku_san_pham}
    Cập nhật đơn đặt hàng tiktok qua API                                    ${list_sku_san_pham}    ${tiktok_shop}          ${order_id}     order_status=112
    Call webhook tiktok                                                     ${order_id}             ${tiktok_shop}
    Tạo biến thứ tự cho đơn hàng tiktok                                     2                       ${order_id}

    Tạo đơn đặt hàng Tiktok                                                 ${list_sku_san_pham}
    Cập nhật đơn đặt hàng tiktok qua API                                    ${list_sku_san_pham}    ${tiktok_shop}          ${order_id}     order_status=112
    Call webhook tiktok                                                     ${order_id}             ${tiktok_shop}
    Tạo biến thứ tự cho đơn hàng tiktok                                     3                       ${order_id}

    Tạo đơn trả hàng hoàn tiền sàn Tiktok                                   ${order_id_1}             1
    Tạo biến thứ tự cho đơn hàng trả hàng hoàn tiền                         1                       ${reverse_order_id}
    Tạo đơn trả hàng hoàn tiền sàn Tiktok                                   ${order_id_2}             1
    Tạo biến thứ tự cho đơn hàng trả hàng hoàn tiền                         2                       ${reverse_order_id}
    Tạo đơn trả hàng hoàn tiền sàn Tiktok                                   ${order_id_3}             1
    Tạo biến thứ tự cho đơn hàng trả hàng hoàn tiền                         3                       ${reverse_order_id}
    log    ${reverse_order_id_1}
    log    ${reverse_order_id_2}
    log    ${reverse_order_id_3}
    Kiểm tra hiển thị thông báo khi có > 2 yêu cầu                          ${reverse_order_id_3}   ${reverse_order_id_2}

Check thông báo chưa đọc
    [Tags]    KOL-17551   smoke    system    mobile-api    pro    dev
    Kiểm tra hàng hóa KV đã được tạo                                        ${ma_hh_kv}     ${ten_hh_kv}
    Lấy thông tin cấu hình thiết lập                                        tiktok
    Bật đồng bộ tồn                                                         tiktok       1
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok                ${tiktok_shop}     ${list_sku_san_pham}[0]     ${ma_hh_kv}
    Tạo đơn đặt hàng Tiktok                                                 ${list_sku_san_pham}
    Cập nhật đơn đặt hàng tiktok qua API                                    ${list_sku_san_pham}    ${tiktok_shop}          ${order_id}     order_status=112
    Call webhook tiktok                                                     ${order_id}             ${tiktok_shop}
    Tạo đơn trả hàng hoàn tiền sàn Tiktok                                   ${order_id}             1
    Kiểm tra hiển thị thông báo có đơn trả hàng hoàn tiền ở app             ${reverse_order_id}
    Lấy ID thông báo                                                        ${reverse_order_id}
    Kiểm tra thông báo chưa đọc                                             ${id_thong_bao}      'Seen': False      'Readed': False

Check thông báo chưa đọc
    [Tags]    KOL-17552   smoke    system    mobile-api    pro    dev
    Kiểm tra hàng hóa KV đã được tạo                                        ${ma_hh_kv}     ${ten_hh_kv}
    Lấy thông tin cấu hình thiết lập                                        tiktok
    Bật đồng bộ tồn                                                         tiktok       1
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok                ${tiktok_shop}     ${list_sku_san_pham}[0]     ${ma_hh_kv}
    Tạo đơn đặt hàng Tiktok                                                 ${list_sku_san_pham}
    Cập nhật đơn đặt hàng tiktok qua API                                    ${list_sku_san_pham}    ${tiktok_shop}          ${order_id}     order_status=112
    Call webhook tiktok                                                     ${order_id}             ${tiktok_shop}
    Tạo đơn trả hàng hoàn tiền sàn Tiktok                                   ${order_id}             1
    Kiểm tra hiển thị thông báo có đơn trả hàng hoàn tiền ở app             ${reverse_order_id}
    Lấy ID thông báo                                                        ${reverse_order_id}
    Kiểm tra thông báo chưa đọc                                             ${id_thong_bao}      'Seen': False      'Readed': False
    Click đọc thông báo                                                     ${id_thong_bao}
    Kiểm tra thông báo đã đọc                                               ${id_thong_bao}      'Seen': True       'Readed': True

Check số lượng thông báo trên Badge
    [Tags]    KOL-17553   smoke    system    mobile-api    pro    dev
    Lấy số lượng thông báo                                                  list_msg_1
    Kiểm tra hàng hóa KV đã được tạo                                        ${ma_hh_kv}     ${ten_hh_kv}
    Lấy thông tin cấu hình thiết lập                                        tiktok
    Bật đồng bộ tồn                                                         tiktok       1
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok                ${tiktok_shop}     ${list_sku_san_pham}[0]     ${ma_hh_kv}
    Tạo đơn đặt hàng Tiktok                                                 ${list_sku_san_pham}
    Cập nhật đơn đặt hàng tiktok qua API                                    ${list_sku_san_pham}    ${tiktok_shop}          ${order_id}     order_status=112
    Call webhook tiktok                                                     ${order_id}             ${tiktok_shop}
    Tạo đơn trả hàng hoàn tiền sàn Tiktok                                   ${order_id}             1
    Kiểm tra hiển thị thông báo có đơn trả hàng hoàn tiền ở app             ${reverse_order_id}
    Lấy số lượng thông báo                                                  list_msg_2
    Kiểm tra số lượng thông báo trước và sau                                ${list_msg_1}     ${list_msg_2}

Check số lượng thông báo khi có thông báo của cả đơn hàng mới, đơn từ Mykiot, đơn trả hàng hoàn tiền
#    [Tags]    KOL-17563   smoke    system    mobile-api    pro    dev
    Lấy số lượng thông báo                                                  list_msg_1
    Kiểm tra hàng hóa KV đã được tạo                                        ${ma_hh_kv}     ${ten_hh_kv}
    Lấy thông tin cấu hình thiết lập                                        tiktok
    Bật đồng bộ tồn                                                         tiktok       1
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok                ${tiktok_shop}     ${list_sku_san_pham}[0]     ${ma_hh_kv}
    Tạo đơn đặt hàng Tiktok                                                 ${list_sku_san_pham}
    Cập nhật đơn đặt hàng tiktok qua API                                    ${list_sku_san_pham}    ${tiktok_shop}          ${order_id}     order_status=112
    Call webhook tiktok                                                     ${order_id}             ${tiktok_shop}
    Lấy số lượng thông báo                                                  list_msg_1
    Tạo đơn trả hàng hoàn tiền sàn Tiktok                                   ${order_id}             1
    Kiểm tra hiển thị thông báo có đơn trả hàng hoàn tiền ở app             ${reverse_order_id}
    Lấy ID thông báo                                                        ${reverse_order_id}
    Lấy số lượng thông báo                                                  list_msg_2
    Kiểm tra số lượng thông báo trước và sau khi tạo đơn                    ${list_msg_1}     ${list_msg_2}
    Kiểm tra thông báo chưa đọc                                             ${id_thong_bao}      'Seen': False      'Readed': False
    Click đọc thông báo                                                     ${id_thong_bao}
    Kiểm tra thông báo đã đọc                                               ${id_thong_bao}      'Seen': True       'Readed': True
    Lấy số lượng thông báo                                                  list_msg_3
    Kiểm tra số lượng thông báo trước và sau khi đọc thông báo              ${list_msg_2}     ${list_msg_3}

*** Keywords ***
Login qua API
    Get BearerToken as suite variable    admin
    Lấy access token của sàn    tiktok
    ${channel_id}     Get tiktok channel id thr API      ${tiktok_shop}
    set suite variable    ${channel_id}     ${channel_id}

Set bearer token cho testcase mobile
    ${bearertoken}    ${resp.cookies}    get bearertoken from api      admin
    set test variable      ${bearertoken}     ${bearertoken}
    set test variable      ${resp.cookies}     ${resp.cookies}

Kiểm tra hiển thị thông báo có đơn trả hàng hoàn tiền ở app
    [Arguments]    ${reverse_order_id}      ${page}=1      ${limit}=25
    wait until keyword succeeds      ${retry}x     ${retry_interval}    Kiểm tra có thông báo yêu cầu trả hàng hoàn tiền    ${reverse_order_id}    ${page}      ${limit}

Kiểm tra có thông báo yêu cầu trả hàng hoàn tiền
    [Arguments]    ${reverse_order_id}    ${page}      ${limit}
    ${response}    Lấy danh sách thông báo     ${page}      ${limit}
    should contain      ${response.text}    Vui lòng phản hồi yêu cầu <strong>${reverse_order_id}

Kiểm tra title thông báo trên app
    [Arguments]    ${page}=1      ${limit}=25
    ${response}    Lấy danh sách thông báo     ${page}      ${limit}
    should contain      ${response.text}    Bạn có 1 yêu cầu trả hàng hoàn tiền mới từ Tiktok Shop

Tạo biến thứ tự cho đơn hàng trả hàng hoàn tiền
    [Arguments]    ${number}       ${reverse_order_id}
    set test variable    ${reverse_order_id_${number}}      ${reverse_order_id}

Tạo biến thứ tự cho đơn hàng tiktok
    [Arguments]    ${number}       ${order_id}
    set test variable    ${order_id_${number}}      ${order_id}

Kiểm tra hiển thị thông báo khi có > 2 yêu cầu
    [Arguments]    ${reverse_order_id_1}     ${reverse_order_id_2}       ${page}=1      ${limit}=25
    wait until keyword succeeds      ${retry}x     ${retry_interval}    Kiểm tra thông báo khi có > 2 yêu cầu    ${reverse_order_id_1}     ${reverse_order_id_2}       ${page}      ${limit}

Kiểm tra thông báo khi có > 2 yêu cầu
    [Arguments]    ${reverse_order_id_3}     ${reverse_order_id_2}       ${page}=1      ${limit}=25
    ${date}    get time
    ${time_return}    add time to date        ${date}    2 days
    ${time_return}    convert date     ${time_return}       result_format=%d/%m/%Y
    ${response}    Lấy danh sách thông báo     ${page}      ${limit}
    ${check}    run keyword and return status     should contain      ${response.text}    Vui lòng phản hồi yêu cầu <strong>${reverse_order_id_3}, ${reverse_order_id_2} và 1 yêu cầu khác</strong> trước <strong>${time_return}</strong> để tránh việc sàn tự động xác nhận và hoàn trả cho người mua.
    run keyword if    '${check}'=='False'   should contain      ${response.text}    Vui lòng phản hồi yêu cầu <strong>${reverse_order_id_2}, ${reverse_order_id_3} và 1 yêu cầu khác</strong> trước <strong>${time_return}</strong> để tránh việc sàn tự động xác nhận và hoàn trả cho người mua.

Kiểm tra số lượng thông báo trước và sau
    [Arguments]     ${list_msg_before}    ${list_msg_affter}
    ${lg}    get length    ${list_msg_before}
    FOR    ${i}    IN RANGE    ${lg}
        ${check}     evaluate     ${list_msg_before}[${i}]-${list_msg_affter}[${i}]
        should be equal as strings    ${check}     -1
    END

Lấy số lượng thông báo
    [Arguments]      ${list_msg_name}
    ${list1}     create list
    set test variable    ${${list_msg_name}}      ${list1}
    ${resp}    Lấy danh sách thông báo     limit=10
    ${total}     get regexp matches     ${resp.text}      total..(\\d+)     1
    ${unseen}     get regexp matches    ${resp.text}     unseen..(\\d+)     1
    ${unread}     get regexp matches    ${resp.text}     unread..(\\d+)     1
    append to list       ${${list_msg_name}}     ${total}[0]     ${unseen}[0]    ${unread}[0]
    log    ${${list_msg_name}}

Lấy ID thông báo
    [Arguments]    ${return_id}
    ${id_thong_bao}    Lấy ID thông báo theo mã Return ID    ${return_id}
    set test variable    ${id_thong_bao}     ${id_thong_bao}

Kiểm tra thông báo trả hàng hoàn tiền
    [Arguments]    ${return_id}     @{check_msg}
    ${retry_1}    evaluate     ${retry}-1
    FOR    ${i}    IN RANGE     ${retry}
        ${resp}    Lấy danh sách thông báo     limit=10
        ${check}    run keyword and return status     should contain     ${resp.text}     "ReturnId":${return_id}
        exit for loop if     ${check}
        run keyword if    '${check}'=='False'     sleep     ${retry_interval}
        run keyword if     '${i}'=='${retry_1}'    FAIL    không có thông báo trả hàng hoàn tiền cho đơn ${return_id}
    END
    should contain regexp matches in string     ${resp.text}    @{check_msg}

Kiểm tra số lượng thông báo trước và sau khi đọc thông báo
    [Arguments]     ${list_msg_before}    ${list_msg_affter}
    ${lg}    get length    ${list_msg_before}
    FOR    ${i}    IN RANGE    1    ${lg}
        ${check}     evaluate     ${list_msg_before}[${i}]-${list_msg_affter}[${i}]
        should be equal as strings    ${check}     1
    END

Kiểm tra số lượng thông báo trước và sau khi tạo đơn
    [Arguments]     ${list_msg_before}    ${list_msg_affter}
    ${lg}    get length    ${list_msg_before}
    FOR    ${i}    IN RANGE    ${lg}
        ${check}     evaluate     ${list_msg_affter}[${i}]-${list_msg_before}[${i}]
        should not be equal as strings    ${check}     0
    END