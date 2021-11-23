*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../../Web/KiotViet/Giao_dich/dat_hang.robot
Resource           ../../../../Api/api_hanghoa.robot
Resource           ../../../../Api/api_shopee.robot
Resource           ../../../../Web/KiotViet/Thiet_Lap/thiet_lap_cua_hang.robot
Resource           ../../../../Api/api_access.robot
Resource           ../../../../Api/api_mhbh_dathang.robot
Resource           ../../../../Web/KiotViet/Ban_hang/ban_hang.robot
Resource           ../../../../Web/KiotViet/Hang_Hoa/danh_muc.robot
Resource           ../../../../Web/KiotViet/Giao_dich/hoa_don.robot


Suite Setup           Get BearerToken as suite variable    admin
Suite Teardown     Close all browsers
*** Variables ***
${ten_kenh_ban}    Shopee


*** Test Cases ***
Tạo_đơn_đặt_hàng_trên_sàn_Shopee
    [Tags]    shopee_Synch_Case1
    [Setup]    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    ${list_ten_san_pham}     ${list_sku_san_pham}    Lấy Danh sách tên và Sku hàng hoá đã liên kết với hàng KV trên sàn TMDT    ${ten_kenh_ban}    ${shopee_shop}
#    ${list_prs_num}     create dictionary    ${ma_sku}[6]=3


Đồng bộ đơn hàng thành công qua danh sách lỗi
    [Documentation]    case1: Hàng hóa chưa được liên kết     expect: 1: Đơn hiển thị trong DS đơn lỗi
    ...    case2: liên kết hàng hoá với hàng trên KV      expect: đơn được đồng bộ thành công qua danh sách lỗi
    [Tags]    shopee_Synch_Case3
    [Setup]    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
    #case 1
    Đi đến 'Thiết lập cửa hàng'
    ${ten_san_pham_tren_san}    ${ma_sku}    Lấy Danh sách tên và Sku hàng hoá Chưa liên kết trên sàn TMDT    ${ten_kenh_ban}    ${shopee_shop}
    ${list_prs_num}     create dictionary    ${ma_sku}[6]=3
    ${ma_dh_kv}    ${get_item_id}    Tạo đơn đặt hàng trên sàn shopee với sản phẩm chưa có liên kết với hàng của KV    ${shopee_shop}    ${list_prs_num}   80000    0   Test kh shopee   Quận Hoàn Kiếm     Nguyễn Du    098745214    True
    # check trên giao diện
    Đi đến trang 'đặt hàng'
    Check kết quả Tạo đơn đặt hàng trên sàn shopee với sản phẩm chưa có liên kết với hàng của KV    ${ma_dh_kv}    ${get_item_id}
    #CASE 2
    Đi đến 'Thiết lập cửa hàng'
    Tìm kiếm hàng hoá trên sàn tmdt    ${ten_kenh_ban}    ${shopee_shop}    ${ten_san_pham_tren_san}[6]
    Liên kết tay sản phẩm trên sàn với sản phẩm KV    ${ten_san_pham_tren_san}[6]    ${ten_san_pham_KV}
    Đóng menu danh sách hàng liên kết
    # đồng bộ đơn qua danh sách lỗi
    Đi đến trang 'đặt hàng'
    Đồng bộ đơn hàng qua danh sách đặt hàng lỗi    ${ma_dh_kv}
    Check kết quả tạo đơn hàng vừa đặt tren trang Giao dịch đặt hàng    ${ma_dh_kv}
    [Teardown]    run keywordS    Xoá liên kết hàng hoá    ${ten_san_pham_tren_san}[6]    AND    Delete order frm Order code    ${ma_dh_kv}
*** Keywords ***
Tạo đơn đặt hàng trên sàn shopee với sản phẩm đã liên kết với hàng của KV
    [Arguments]    ${input_shop_shopee}     ${list_product_num}       ${input_price}    ${giam_gia_dh}    ${ten_kh}     ${dia_chi}   ${phuong_xa}   ${dien_thoai}     ${gen_kh}
    #tính tổng tiền hàng, số lượng đặt af ex
    ${list_product}   Get Dictionary Keys     ${list_product_num}
    ${list_nums}   Get Dictionary Values     ${list_product_num}
    ${list_order_summary}    Get list order summary frm product API    ${list_product}
    ${result_tongso_dh}    Set Variable        ${list_order_summary[0]}
    ${result_tongtienhang}    Multiplication and round    ${input_price}     ${list_nums[0]}
    ${result_khachcantra}      Minus   ${result_tongtienhang}      ${giam_gia_dh}
    #tạo đơn đặt hàng shopee
    ${get_ma_dh_shopee}    Create order Shopee thr API      ${input_shop_shopee}  ${list_product_num}    ${input_price}     ${giam_gia_dh}    ${ten_kh}     ${dia_chi}   ${phuong_xa}   ${dien_thoai}
    ${ma_dh_kv}   Set Variable    DHSPE_${get_ma_dh_shopee}
    Wait Until Keyword Succeeds    10x    30s    Assert order exist succeed    ${ma_dh_kv}
    ${ma_kh}   Get customer code by ma dh frm API    ${ma_dh_kv}
    #${result_ma_kh}   Set Variable If    '${gen_kh}'!='True' and ${get_id_kh}!=0   ${get_ma_kh}    ${ma_kh}
    Update order status cancelled Shopee thr API    ${input_shop_shopee}   ${get_ma_dh_shopee}    CANCELLED  LOGISTICS_READY
    #assert value order
    Assert values by order code until succeed     ${ma_dh_kv}    ${ma_kh}    4    ${result_khachcantra}    0    ${giam_gia_dh}
    Assert delivery info by order code until succeed    ${ma_dh_kv}    SHOPEE    ${ten_kh}    0    ${dia_chi}    ${phuong_xa}
    ${order_summary_af_execute}    Get list order summary frm product API    ${list_product}
    Should Be Equal As Numbers    ${order_summary_af_execute[0]}    ${result_tongso_dh}
Check kết quả tạo đơn hàng vừa đặt tren trang Giao dịch đặt hàng
    [Arguments]    ${ma_phieu_dat_hang}    ${ten_hang_hoa}
    Đi đến trang 'đặt hàng'
    ${res}    Tìm kiếm đơn hàng theo mã phiếu đặt    ${ma_phieu_dat_hang}
    should contains     ${res}    ${ten_hang_hoa}

Liên kết tay sản phẩm trên sàn với sản phẩm KV
    [Arguments]    ${ten_san_pham_tren_san}    ${ten_san_pham_kv}
    Wait Element And Click    ${textbox_chon_hang_lien_ket}
    wait element and input text    ${input_chon_hang_lien_ket}    ${ten_san_pham_kv}
    wait until page finish loading
    press keys    ${input_chon_hang_lien_ket}    ENTER
    wait until page finish loading
Tạo đơn đặt hàng trên sàn shopee với sản phẩm chưa có liên kết với hàng của KV
     [Arguments]    ${input_shop_shopee}     ${list_product_num}     ${input_price}    ${giam_gia_dh}    ${ten_kh}     ${dia_chi}   ${phuong_xa}   ${dien_thoai}     ${gen_kh}
     #    tính tổng tiền hàng, số lượng đặt
    ${list_product}   Get Dictionary Keys     ${list_product_num}
    ${list_nums}   Get Dictionary Values     ${list_product_num}
    ${list_tongso_dh}    Computation list result order summary af excute    ${list_product}   ${list_nums}
    ${result_tongtienhang}    Multiplication and round    ${input_price}     ${list_nums[0]}
    ${result_khachcantra}      Minus   ${result_tongtienhang}      ${giam_gia_dh}
    #   tạo đơn đặt hàng shopee
    ${get_ma_dh_shopee}    ${item_id}    Create order Shopee thr API using Shopee Product Sku     ${input_shop_shopee}  ${list_product_num}    ${input_price}     ${giam_gia_dh}    ${ten_kh}     ${dia_chi}   ${phuong_xa}   ${dien_thoai}
    ${ma_dh_kv}   Set Variable    DHSPE_${get_ma_dh_shopee}
    [Return]    ${ma_dh_kv}    ${item_id}

Check kết quả Tạo đơn đặt hàng trên sàn shopee với sản phẩm chưa có liên kết với hàng của KV
    [Arguments]    ${ma_dh_kv}    ${item_id}
    FOR    ${i}    IN RANGE    4
        Wait Element And Click    ${button_kvopenSyncSalesChannel}
        Wait Element And Input Text    ${text_box_tim_kiem_theo_ma_dat_hang}    ${ma_dh_kv}
        press keys    ${text_box_tim_kiem_theo_ma_dat_hang}    ENTER
        wait until page finish loading
        ${chk}    run keyword and return status    wait until element is enabled     ${xpath_results_search}
        ${results}    run keyword if    '${chk}'=='True'     get text    ${xpath_results_search}
        ${check}    run keyword and return status    should contains      ${results}     Hàng hóa (${item_id}) chưa liên kết với hàng hóa nào trên KiotViet;    ${ma_dh_kv}
        click element   ${button_close_oder_errors}
        exit for loop if   '${check}'=='True'
        sleep    10
        run keyword if    '${i}'=='3'   failure occurred
    END

Đồng bộ đơn hàng qua danh sách đặt hàng lỗi
    [Arguments]    ${ma_dh_kv}
    Wait Element And Click    ${button_kvopenSyncSalesChannel}
    Wait Element And Input Text    ${text_box_tim_kiem_theo_ma_dat_hang}    ${ma_dh_kv}
    press keys    ${text_box_tim_kiem_theo_ma_dat_hang}    ENTER
    wait until page finish loading
    wait element and click    //a[@title="Đồng bộ lại"]
    wait until page finish loading

Check kết quả tạo đơn hàng vừa đặt tren trang Giao dịch đặt hàng
    [Arguments]    ${ma_phieu_dat_hang}    #${ten_hang_hoa}
    Đi đến trang 'đặt hàng'
    Tìm kiếm đơn hàng theo mã phiếu đặt    ${ma_phieu_dat_hang}
    ${results}    wait element and get text    ${xpath_hoa_don_dat_hang}
    log    ${results}
#    should contains     ${results}    ${ten_hang_hoa}
Xoá liên kết hàng hoá
    [Arguments]     ${ten_san_pham_tren_san}
    Đi đến 'Thiết lập cửa hàng'
    xoá hàng hoá liên kết trên sàn và KV    ${ten_kenh_ban}    ${ten_shop}    ${ten_san_pham_tren_san}