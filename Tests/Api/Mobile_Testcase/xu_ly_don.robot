*** Settings ***
Library       String
Library       DateTime
Resource      ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource      ../../../Api/Mobile/api_hang_hoa.robot
Resource      ../../../Api/Mobile/api_dang_nhap.robot
Resource      ../../../Api/Mobile/api_bao_cao_ban_hang.robot
Resource      ../../../Api/Mobile/api_khach_hang.robot
Resource      ../../../Api/Mobile/api_don_hang.robot
Resource      ../../../Api/Mobile/api_mykiot.robot
Resource      ../../../Api/Mobile/api_man_hinh_tong_quan.robot
Resource      ../../../Api/Mobile/api_thiet_lap_gian_hang.robot
Resource      ../../../Api/Mobile/api_thu_chi.robot
Resource      ../../../Common/Lib/common_keywords.robot
Resource      ../../../Api/api_thietlap.robot
Resource      ../../../Api/Mobile/api_shopee.robot
Resource      ../../../Api/Mobile/api_xu_ly_don.robot
Resource      xu_ly_don_kw.robot

Test Setup     Set bearer token cho testcase mobile
*** Variables ***
${hang_test}                        hàng test
${ma_hang_test}                     SP000369
${hh_test_don_hang}                 test don hang
${ma_hh_test_don_hang}              SP000060
${kh_test_don_hang}                 kh test don hang
${sdt_kh_test_don_hang}             0123456789
${hh_test_mykiot}                   Kẹo chipchip
${ten_hh_co_anh}                    hh co anh
${hh_nhieu_thuoc_tinh}              hh nhieu thuoc tinh
${hh_don_vi_tinh}                   hàng đơn vị tính 1
@{list_productName}                 test don hang           Kẹo chipchip
*** Test Cases ***
Tab xử lý đơn - Chưa xử lý - đơn đặt hàng kv - khách kv - tiền mặt/ck(có giao hàng) - trả đủ/thừa - thanh toán
    [Tags]    KOL-15302      api-mobile     smoke       system      free
    Kiểm tra hàng hóa KV đã tạo                             ${hh_test_don_hang}         auto_test
    Kiểm tra khách hàng KV đã tồn tại                       ${sdt_kh_test_don_hang}
    Get thông tin công nợ KH trước khi đặt hàng             ${sdt_kh_test_don_hang}
    Tạo đơn đặt hàng có Khách hàng và Tính vào công nợ      ${sdt_kh_test_don_hang}     ${hh_test_don_hang}     3                   13000
    Lấy thông tin đơn đặt hàng vừa tạo
    Kiểm tra thông tin đơn hàng                             ${id_don_hang}              ${ma_don_hang}          "Total":3000        "TotalPayment":13000
    So sánh công nợ của khách hàng sau khi đặt hàng         ${sdt_kh_test_don_hang}     ${cong_no_truoc_order}                      -13000.0
    [Teardown]    Hủy đơn đặt hàng trên màn hình đặt hàng   ${id_don_hang}

Tab xử lý đơn - Chưa xử lý - Đơn đặt hàng kv - khách lẻ - ko giao hàng - thanh toán tiền mặt/chuyển khoản - trả đủ/thừa - thêm sản phẩm - thanh toán
    [Tags]    KOL-15291      api-mobile     smoke       system      free
    Kiểm tra hàng hóa KV đã tạo                                                 ${hh_test_don_hang}        auto_test
    Lấy ID hàng hóa KV                                                               ${hh_test_don_hang}
    Tạo đơn đặt hàng KV theo id hàng hóa                                             ${id_hang_hoa}
    Xử lý đơn sau đó kiểm tra số tiền khách cần trả và khách thanh toán              ${ma_hh_test_don_hang}     ${ma_don_hang}      ${OrderId}     ${order_detail_id}      ${so_luong}

[Tab xử lý đơn - Chưa xử lý - đơn đặt hàng kv - khách kv - có giao ship cod - thêm sản phẩm - thanh toán
    [Tags]    KOL-15299      api-mobile     smoke       system      free
    Kiểm tra hàng hóa KV đã tạo                                       ${hh_test_don_hang}         auto_test
    Lấy ID hàng hóa KV                                                ${hh_test_don_hang}
    Kiểm tra khách hàng KV đã tồn tại                                 ${sdt_kh_test_don_hang}
    Bật/tắt thiết lập mặc định chọn giao hàng khi tạo đơn             false
    Tạo đơn đặt hàng với khách KV và nhập thông tin giao hàng         ${hh_test_don_hang}         ${sdt_kh_test_don_hang}  ${kh_test_don_hang}
    Xử lý đơn với khách KV có ship COD và thêm sản phẩm thanh toán    ${sdt_kh_test_don_hang}     ${ma_hh_test_don_hang}    ${hh_test_don_hang}     ${ma_hang_test}     ${hang_test}     ${ma_don_hang}      ${OrderId}

[Tab xử lý đơn - Chưa xử lý - Đơn đặt hàng kv - khách kv - ko giao hàng - thanh toán tiền mặt/chuyển khoản - trả thừa - tính vào công nợ - thanh toán]
    [Tags]    KOL-15290      api-mobile     smoke       system        free
    Kiểm tra khách hàng KV đã tồn tại                   ${sdt_kh_test_don_hang}
    Kiểm tra hàng hóa KV đã tạo                         ${hh_test_don_hang}        auto_test
    Get công nợ của khách hàng theo sdt                 ${sdt_kh_test_don_hang}
    Tạo đơn hàng với khách hàng KV và tính vào công nợ                             ${sdt_kh_test_don_hang}    ${hh_test_don_hang}      1                   20000
    Kiểm tra thông tin đơn hàng                         ${id_don_hang}             ${ma_don_hang}             "TotalPayment":20000     "Total":1000.0000
    Xử lý đơn bằng cách ấn thanh toán đơn hàng và không hoàn trả tạm ứng           ${sdt_kh_test_don_hang}    ${hh_test_don_hang}   ${ma_don_hang}      ${id_don_hang}     ${order_detail_id}
    So sánh công nợ của khách hàng sau khi xử lý đơn    ${sdt_kh_test_don_hang}    ${cong_no}                 -19000

[Xử lý đơn - Chưa xử lý] [Xử lý đơn] của Đơn thường - KH KO - Chưa thanh toán
    [Tags]    KOL-12424      api-mobile     system        free
    Kiểm tra khách hàng KV đã tồn tại                     ${sdt_kh_test_don_hang}
    Kiểm tra hàng hóa KV đã tạo                           ${hh_test_don_hang}             auto_test
    Get công nợ của khách hàng theo sdt                   ${sdt_kh_test_don_hang}
    Tạo đơn hàng với khách hàng KV và tính vào công nợ    ${sdt_kh_test_don_hang}         ${hh_test_don_hang}        1                   0
    Xử lý đơn tính vào công nợ và tạo hóa đơn thành công  ${sdt_kh_test_don_hang}         ${ma_hh_test_don_hang}     ${ma_don_hang}      ${id_don_hang}     ${order_detail_id}
    Kiểm tra cộng nợ KH có thông tin của HĐ và Phiếu thu  ${sdt_kh_test_don_hang}         ${ma_hoa_don}

[Xử lý đơn - Chưa xử lý] [Xử lý đơn] của Đơn thường - HĐ lấy 1 phần - KH lẻ - Chưa thanh toán
    [Tags]    KOL-12435      api-mobile     system        free
    Kiểm tra hàng hóa KV đã tạo                           ${hang_test}                    auto_test
    Kiểm tra hàng hóa KV đã tạo                           ${hh_test_don_hang}             auto_test
    Tạo đơn đặt hàng có 2 hàng hóa và get mã đơn hàng     ${hh_test_don_hang}             ${hang_test}
    Kiểm tra đơn hàng có trong tab Chưa xử lý             ${ma_don_hang}
    Xử lý đơn với việc xóa bớt hàng hóa trong đơn         ${ma_hh_test_don_hang}          ${ma_don_hang}      ${id_don_hang}     ${order_detail_id}     1
    Kiểm tra đơn hàng không còn trong tab Chưa xử lý      ${ma_don_hang}

[Xử lý đơn - Chưa xử lý] Cập nhật Giao hàng của Đơn thường - khách cụ thể - giao hàng - ko [Địa chỉ nhận hàng]
    [Tags]    KOL-12393      api-mobile     system        free
    Tạo mới KH KV
    Tạo đơn hàng có bật giao hàng theo tên hàng hóa và id khách hàng        ${hh_test_don_hang}    ${dien_thoai}
    Xử lý đơn có giao hàng bằng việc thêm mới địa chỉ nhận hàng             ${hh_test_don_hang}    ${ma_hh_test_don_hang}    ${ma_don_hang}      ${id_don_hang}     ${order_detail_id}

[Xử lý đơn - Chưa xử lý] [Hủy đơn] của Đơn thường - KH KO - Đã thanh toán
    [Tags]    KOL-12420      api-mobile     system        free
    Kiểm tra hàng hóa KV đã tạo                           ${hh_test_don_hang}               auto_test
    Kiểm tra khách hàng KV đã tồn tại                     ${sdt_kh_test_don_hang}
    Get ID hàng hóa theo tên hàng hóa                     ${hh_test_don_hang}
    Tạo đơn đặt hàng đã thanh toán có giao hàng và KH xác định    ${sdt_kh_test_don_hang}   ${id_hang_hoa}     ${hh_test_don_hang}    ${ma_hh_test_don_hang}    1000
    Get công nợ của khách hàng theo sdt                   ${sdt_kh_test_don_hang}
    Hủy đơn hàng                                          ${id_don_hang}
    So sánh công nợ của khách hàng sau khi xử lý đơn      ${sdt_kh_test_don_hang}           ${cong_no}    1000

[Xử lý đơn - Chưa xử lý] [Hủy đơn] của Đơn thường - khách lẻ - đã thanh toán
    [Tags]    KOL-12418      api-mobile     system        free
    Kiểm tra hàng hóa KV đã tạo                             ${hh_test_don_hang}             auto_test
    Tạo đơn hàng khách lẻ đã thanh toán theo tên hàng hóa   ${hh_test_don_hang}
    Hủy đơn hàng                                            ${id_don_hang}

[Xử lý đơn - Chưa xử lý] Cập nhật Hàng hóa của Đơn thường - thay đổi SL HH trong đơn + thay đổi giá sản phẩm
    [Tags]    KOL-12341      api-mobile     system        free
    Kiểm tra hàng hóa KV đã tạo                                              ${hh_test_don_hang}        auto_test
    Lấy ID hàng hóa KV                                                       ${hh_test_don_hang}
    Tạo đơn đặt hàng KV theo id hàng hóa                                     ${id_hang_hoa}
    Thay đổi số lượng HH, giảm giá HH trong đơn theo %                       ${ma_hh_test_don_hang}     ${ma_don_hang}   ${OrderId}      ${so_luong}    2    50
    Kiểm tra đơn hàng được cập nhật số lượng và giá sau khi xử lý đơn        ${ma_hoa_don}              ${so_luong}      ${tong_tien}

[Xử lý đơn - Chưa xử lý] [Xử lý đơn] của Đơn thường - KH KO - Đã thanh toán
    [Tags]    KOL-12425      api-mobile     system        free
    Kiểm tra hàng hóa KV đã tạo                           ${hh_test_don_hang}                auto_test
    Kiểm tra khách hàng KV đã tồn tại                     ${sdt_kh_test_don_hang}
    Get ID hàng hóa theo tên hàng hóa                     ${hh_test_don_hang}
    Tạo đơn đặt hàng đã thanh toán có giao hàng và KH xác định    ${sdt_kh_test_don_hang}    ${id_hang_hoa}     ${hh_test_don_hang}    ${ma_hh_test_don_hang}    1000
    Kiểm tra đơn hàng có trong tab Chưa xử lý             ${ma_don_hang}
    Xử lý đơn hàng đã thanh toán với khách KV             ${sdt_kh_test_don_hang}            ${ma_hh_test_don_hang}     ${ma_don_hang}      ${id_don_hang}     ${order_detail_id}
    Kiểm tra đơn hàng không còn trong tab Chưa xử lý      ${ma_don_hang}
    Kiểm tra cộng nợ KH có thông tin của HĐ và Phiếu thu  ${sdt_kh_test_don_hang}            ${ma_hoa_don}

[Xử lý đơn - Chưa xử lý] Cập nhật [Thời gian bán] của Đơn thường trong tương lai - chưa phiếu thu
    [Tags]    KOL-12336      api-mobile     system        free
    Kiểm tra hàng hóa KV đã tạo                                              ${hh_test_don_hang}        auto_test
    Lấy ID hàng hóa KV                                                       ${hh_test_don_hang}
    Tạo đơn đặt hàng KV theo id hàng hóa                                     ${id_hang_hoa}
    Kiểm tra cập nhật thời gian bán không được vượt thời gian hiện tại       ${ma_don_hang}             ${order_detail_id}

[Xử lý đơn - Chưa xử lý] Cập nhật [Thời gian bán] của Đơn thường trong quá khứ - đã có phiếu thu
    [Tags]    KOL-12339      api-mobile     system        free
    Kiểm tra hàng hóa KV đã tạo                                              ${hh_test_don_hang}        auto_test
    Lấy ID hàng hóa KV                                                       ${hh_test_don_hang}
    Tạo đơn đặt hàng KV theo id hàng hóa                                     ${id_hang_hoa}
    Kiểm tra cập nhật thời gian bán về quá khứ thành công                    ${ma_don_hang}             ${order_detail_id}

[Xử lý đơn - Chưa xử lý] [Xử lý đơn] của Đơn thường - HĐ lấy 1 phần - KH lẻ - Đã thanh toán
    [Tags]    KOL-12446      api-mobile     system        free
    Kiểm tra hàng hóa KV đã tạo                                                         ${hh_test_don_hang}        auto_test
    Kiểm tra hàng hóa KV đã tạo                                                         ${hang_test}               auto_test
    Tạo đơn đặt hàng khách lẻ đã thanh toán có 2 hàng hóa                               ${hh_test_don_hang}        ${hang_test}
    Xử lý đơn bằng cách xóa bớt hàng hóa của đơn đặt hàng khách lẻ đã thanh toán        ${ma_hh_test_don_hang}     ${ma_don_hang}      ${id_don_hang}     ${order_detail_id}
    Kiểm tra đơn hàng không còn trong tab Chưa xử lý                                    ${ma_don_hang}
    Kiểm tra hóa đơn phát sinh có số HH thay đổi và giá thay đổi                        ${id_hoa_don}              1000                1

[Tab xử lý đơn - đã xử lý - đơn hàng có giao - ship cod - hoàn thành và thu tiền]
    [Tags]    KOL-15144      api-mobile     smoke       system        free
    Tạo đơn đặt hàng với khách lẻ đã thanh toán - ship COD       ${hh_test_don_hang}
    Xử lý đơn bằng cách chọn hoàn thành và thu tiền              ${id_hoa_don}          1000

[Tab xử lý đơn - đã xử lý - đơn hàng có giao - ship cod - thu tiền]
    [Tags]    KOL-15141      api-mobile     smoke       system        free
    Tạo đơn đặt hàng với khách lẻ đã thanh toán - ship COD       ${hh_test_don_hang}
    Xử lý đơn bằng cách tap btn thu tiền                         ${id_hoa_don}          1000

[Tab xử lý đơn - đã xử lý - đơn hàng có giao - ship cod - hoàn thành]
    [Tags]    KOL-15143      api-mobile     smoke       system        free
    Tạo đơn đặt hàng với khách lẻ đã thanh toán - ship COD       ${hh_test_don_hang}
    Xử lý đơn bằng cách chọn hoàn thành                          ${id_hoa_don}

[Tab xử lý đơn - đang giao - đơn có giao hàng - ship cod - và chọn giao hàng - thu tiền]
    [Tags]    KOL-15164      api-mobile     smoke       system        free
    Tạo đơn đặt hàng với khách lẻ đã thanh toán - ship COD       ${hh_test_don_hang}
    Xử lý đơn bằng cách chọn giao hàng                           ${id_hoa_don}
    Tap btn thu tiền và hiện message thu tiền thành công         ${id_hoa_don}          1000        ${ma_hoa_don}

[Tab xử lý đơn - đang giao - đơn có giao hàng - ship cod - và chọn giao hàng - hoàn thành]
    [Tags]    KOL-15165      api-mobile     smoke       system        free
    Tạo đơn đặt hàng với khách lẻ đã thanh toán - ship COD       ${hh_test_don_hang}
    Xử lý đơn bằng cách chọn giao hàng                           ${id_hoa_don}
    Xử lý đơn bằng cách chọn hoàn thành                          ${id_hoa_don}
    Kiểm tra đơn hàng đã có tại tab đã giao                      ${ma_hoa_don}

[Tab xử lý đơn - đang giao - đơn có giao hàng - ship cod - và chọn giao hàng - hoàn thành và thu tiền
    [Tags]    KOL-15166      api-mobile     smoke       system        free
    Tạo đơn đặt hàng với khách lẻ đã thanh toán - ship COD       ${hh_test_don_hang}
    Xử lý đơn bằng cách chọn giao hàng                           ${id_hoa_don}
    Xử lý đơn bằng cách chọn hoàn thành và thu tiền              ${id_hoa_don}      1000
    Kiểm tra đơn hàng đã có tại tab đã giao                      ${ma_hoa_don}

[Tab xử lý đơn - đang giao - đơn có giao hàng -tiền mặt/ck trả thiếu - và chọn giao hàng - thu tiền
    [Tags]    KOL-15172      api-mobile     smoke       system        free
    Get công nợ của khách hàng theo sdt                                         ${sdt_kh_test_don_hang}
    Tạo đơn đặt hàng với khách KV đã thanh toán - có giao hàng - trả thiếu      ${hh_test_don_hang}        ${sdt_kh_test_don_hang}      200
    Xử lý đơn bằng cách chọn giao hàng                                          ${id_hoa_don}
    Tap btn thu tiền và hiện message thu tiền thành công                        ${id_hoa_don}              800                          ${ma_hoa_don}
    So sánh công nợ của khách hàng sau khi xử lý đơn                            ${sdt_kh_test_don_hang}    ${cong_no}                   800

[Tab xử lý đơn - đang giao - đơn có giao hàng -tiền mặt/ck trả thiếu - và chọn giao hàng - hoàn thành và thu tiền
    [Tags]    KOL-15174      api-mobile     smoke       system        free
    Get công nợ của khách hàng theo sdt                                         ${sdt_kh_test_don_hang}
    Tạo đơn đặt hàng với khách KV đã thanh toán - có giao hàng - trả thiếu      ${hh_test_don_hang}        ${sdt_kh_test_don_hang}       200
    Xử lý đơn bằng cách chọn giao hàng                                          ${id_hoa_don}
    Xử lý đơn bằng cách chọn hoàn thành và thu tiền                             ${id_hoa_don}              800
    So sánh công nợ của khách hàng sau khi xử lý đơn                            ${sdt_kh_test_don_hang}    ${cong_no}                    800

[Tab xử lý đơn - đã giao - có shipcod - chọn giao hàng - thu tiền]
    [Tags]    KOL-15235      api-mobile     smoke       system        free
    Get công nợ của khách hàng theo sdt                                         ${sdt_kh_test_don_hang}
    Tạo đơn đặt hàng với khách KV đã thanh toán - có giao hàng - COD            ${hh_test_don_hang}        ${sdt_kh_test_don_hang}
    Xử lý đơn bằng cách chọn giao hàng                                          ${id_hoa_don}
    Xử lý đơn bằng cách chọn hoàn thành                                         ${id_hoa_don}
    Tap btn thu tiền và hiện message thu tiền thành công                        ${id_hoa_don}              1000                     ${ma_hoa_don}
    So sánh công nợ của khách hàng sau khi xử lý đơn                            ${sdt_kh_test_don_hang}    ${cong_no}               1000

[Tab xử lý đơn - đã giao - có shipcod - chọn giao hàng -hoàn thành - thu tiền]
    [Tags]    KOL-15236      api-mobile     smoke       system        free
    Get công nợ của khách hàng theo sdt                                         ${sdt_kh_test_don_hang}
    Tạo đơn đặt hàng với khách KV đã thanh toán - có giao hàng - COD            ${hh_test_don_hang}        ${sdt_kh_test_don_hang}
    Xử lý đơn bằng cách chọn giao hàng                                          ${id_hoa_don}
    Xử lý đơn bằng cách chọn hoàn thành                                         ${id_hoa_don}
    Tap btn thu tiền và hiện message thu tiền thành công                        ${id_hoa_don}              1000                     ${ma_hoa_don}
    So sánh công nợ của khách hàng sau khi xử lý đơn                            ${sdt_kh_test_don_hang}    ${cong_no}               1000

[Tab xử lý đơn - đã giao - có shipcod - chọn hoàn thành - hoàn thành -thu tiền]
    [Tags]    KOL-15239      api-mobile     smoke       system        free
    Tạo đơn đặt hàng với khách KV đã thanh toán - có giao hàng - COD            ${hh_test_don_hang}        ${sdt_kh_test_don_hang}
    Get công nợ của khách hàng theo sdt                                         ${sdt_kh_test_don_hang}
    Xử lý đơn bằng cách chọn hoàn thành                                         ${id_hoa_don}
    Xử lý đơn bằng cách chọn hoàn thành                                         ${id_hoa_don}
    Tap btn thu tiền và hiện message thu tiền thành công                        ${id_hoa_don}              1000                 ${ma_hoa_don}       ${sdt_kh_test_don_hang}
    So sánh công nợ của khách hàng sau khi xử lý đơn                            ${sdt_kh_test_don_hang}    ${cong_no}           -1000

[Tab xử lý đơn - đã giao - tiền mặt/ck - trả thiếu/không trả - chọn hoàn thành - thu tiền]
    [Tags]    KOL-15245      api-mobile     smoke       system        free
    Tạo đơn đặt hàng với khách KV đã thanh toán - có giao hàng - trả thiếu      ${hh_test_don_hang}        ${sdt_kh_test_don_hang}  200
    Get công nợ của khách hàng theo sdt                                         ${sdt_kh_test_don_hang}
    Xử lý đơn bằng cách chọn giao hàng                                          ${id_hoa_don}
    Xử lý đơn bằng cách chọn hoàn thành                                         ${id_hoa_don}
    Tap btn thu tiền và hiện message thu tiền thành công                        ${id_hoa_don}              800                      ${ma_hoa_don}       ${sdt_kh_test_don_hang}
    So sánh công nợ của khách hàng sau khi xử lý đơn                            ${sdt_kh_test_don_hang}    ${cong_no}               -800

[Tab xử lý đơn - không giao hàng - tiền mặt - trả thiếu/ ko trả - tiền mặt/ck - Thu tiền]
    [Tags]    KOL-15232      api-mobile     smoke       system        free
    Get công nợ của khách hàng theo sdt                                         ${sdt_kh_test_don_hang}
    Tạo đơn đặt hàng với khách KV đã thanh toán - không giao hàng - trả thiếu   ${hh_test_don_hang}        ${sdt_kh_test_don_hang}      200
    Tap btn thu tiền và hiện message thu tiền thành công                        ${id_hoa_don}              800                          ${ma_hoa_don}
    So sánh công nợ của khách hàng sau khi xử lý đơn                            ${sdt_kh_test_don_hang}    ${cong_no}                   800

[tab xử lý đơn - đã hủy - chi tiết đơn hàng - Đơn KO, KV, MK]
    [Tags]    KOL-15224      api-mobile     smoke       system        free
    Kiểm tra hàng hóa KV đã tạo                                                 ${hh_test_don_hang}        auto_test
    Lấy ID hàng hóa KV                                                          ${hh_test_don_hang}
    Tạo đơn đặt hàng KV theo id hàng hóa                                        ${id_hang_hoa}
    Hủy đơn hàng                                                                ${OrderId}
    Kiểm tra đơn hàng đã có tại tab đơn hủy                                     ${ma_don_hang}
