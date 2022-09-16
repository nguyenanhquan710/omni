*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           tao_don_dat_hang_kw.robot

Suite Setup        Get BearerToken as suite variable    admin
*** Variables ***
${suite_documentation}     TIKTOK
...     1. CHƯA XỬ LÝ      AWAITING_SHIPMENT = 111 = Đang giao - Đang chờ vận chuyển
...     2. ĐÃ XỬ LÝ        AWAITING_COLLECTION = 112 = Đang giao - Đang chờ lấy hàng
...     3. ĐANG GIAO       IN_TRANSIT = 121 = Đã vận chuyển - Đang vận chuyển
...     4.  ĐÃ GIAO        DELIVERED = 122 = Đã vận chuyển - Đã giao hàng
...     Complete = 130 = Đã hoàn thành và không có thông tin hủy đơn hàng (không có thông tin "cancel_reason" "cancel_user")

...     5. TRẢ HÀNG HOÀN TIỀN
...     Chờ tiến hành:  "reverse_status_value": 1, 4
...     Đang tiến hành: "reverse_status_value": 2,3,5
...     Hoàn tiền thành công:"reverse_status_value":  50;
...     Yêu cầu đã hủy: "reverse_status_value":  51;
...     Đã hoàn thành: "reverse_status_value":  100;
...     Đóng: "reverse_status_value":  99;

...     6  ĐƠN HỦY         CANCELLED = 140 = Đã hủy

*** Test Cases ***
[Tiktok] Tạo đơn hàng về tab " Chưa xử lý" và Kiểm tra thao tác xác nhận đơn tiktok
    [Tags]     KOL-11452    tiktok    system    dev   pos-api    order
    [Documentation]     1. Tạo đơn hàng tiktok  A có trạng thái  111 đồng bộ về tab chưa xử lý     2. click xác nhận đơn
        ...     Đơn hàng A xác nhận thành công mất khỏi tab chưa xử lý chuyển sang tab đã xử lý
            ...     Tại tab đã xử lý lọc theo tên gian hàng, tìm kiếm đơn hàng A sẽ hiển thị đơn A
    Tạo đơn đặt hàng Tiktok                         ${list_sku_san_pham}
    Kiểm tra đơn hàng trong DS chưa xử lý           ${order_id}
    Xác nhận đơn hàng tiktok chưa xử lý trên posonline                      ${order_id}
    Kiểm tra đơn hàng trong DS đã xử lý             ${order_id}

[Tiktok] Kiểm tra thao tác sẵn sàng giao đơn tiktok
    [Tags]      KOL-11453    tiktok    system    dev   pos-api    order
    [Documentation]     Tạo đơn hàng A trên gian tiktok trạng thái 112 đồng bộ về tab đã xử lý       Tìm kiếm mã đơn tạo ở bước 1        Click btn "sẵn sàng giao" của đơn hàng
    ...    Đánh dấu sẵn sàng giao thành công cho đơn     Lọc theo chưa sẵn sàng giao không hiển thị đơn hàng A     Lọc theo tab đã sẵn sàng giao hiển thị đơn A
    ...     Tại màn hình tổng quan thành quả hôm nay đơn Đơn sẵn sàng giao + 1
    Tạo đơn đặt hàng Tiktok                         ${list_sku_san_pham}
    Kiểm tra đơn hàng trong DS chưa xử lý           ${order_id}
    Cập nhật đơn đặt hàng tiktok qua API            ${list_sku_san_pham}        ${tiktok_shop}       ${order_id}     order_status=112
    Call webhook tiktok                             ${order_id}                 ${tiktok_shop}
    Kiểm tra đơn hàng trong DS đã xử lý             ${order_id}
    Click sẵn sàng giao với một đơn Tiktok          ${order_id}
    Tìm đơn đặt hàng theo tab                       ${order_id}     processe       order_process=2     # nằm trong tab sẵn sàng giao
    Kiểm tra đơn hàng không ở trạng thái chưa sẵn sàng giao         ${order_id}

[Tiktok] Kiểm tra đơn hàng ở tab " Đang giao "
    [Documentation]     Tạo đơn đặt hàng tại tab chưa xử lý
    [Tags]     KOL-10369    tiktok    system    dev   pos-api    order
    Tạo đơn đặt hàng Tiktok                         ${list_sku_san_pham}
    Kiểm tra đơn hàng trong DS chưa xử lý           ${order_id}
    Cập nhật đơn đặt hàng tiktok qua API            ${list_sku_san_pham}    ${tiktok_shop}       ${order_id}     order_status=112
    Call webhook tiktok                             ${order_id}             ${tiktok_shop}
    Kiểm tra đơn hàng trong DS đã xử lý             ${order_id}
    Cập nhật đơn đặt hàng tiktok qua API            ${list_sku_san_pham}    ${tiktok_shop}       ${order_id}     order_status=121
    Call webhook tiktok                             ${order_id}             ${tiktok_shop}
    Kiểm tra đơn hàng trong DS Đang giao            ${order_id}

[Tiktok] Tạo đơn hàng đồng bộ về tab đã xử lý và kiểm tra In phiếu giao hàng
    [Documentation]     Tạo đơn hàng A trên gian tiktok trạng thái 112 đồng bộ về tab đã xử lý       Lọc theo trạng thái chưa in phiếu giao
    ...     Tìm kiếm mã đơn hàng A     Click btn "in phiếu giao" của đơn hàng
#    [Tags]     KOL-11455    tiktok    system    dev   pos-api    order
    Tạo đơn đặt hàng Tiktok                         ${list_sku_san_pham}
    Kiểm tra đơn hàng trong DS chưa xử lý           ${order_id}
    Cập nhật đơn đặt hàng tiktok qua API            ${list_sku_san_pham}        ${tiktok_shop}       ${order_id}     order_status=112
    Call webhook tiktok                             ${order_id}                 ${tiktok_shop}
    Kiểm tra đơn hàng trong DS đã xử lý             ${order_id}
#    In phiếu giao cho đơn hàng Tiktok               ${order_id}
    Tìm đơn đặt hàng theo tab           ${order_id}    processe       order_print_status=2    # order_print_status=2    đã in phiếu giao

[Tiktok] Kiểm tra đơn hàng ở tab " Đã giao "
    [Tags]     KOL-10372    tiktok    system    dev   pos-api    order
    Tạo đơn đặt hàng Tiktok                         ${list_sku_san_pham}
    Kiểm tra đơn hàng trong DS chưa xử lý           ${order_id}
    # đã xử lý
    Cập nhật đơn đặt hàng tiktok qua API            ${list_sku_san_pham}    ${tiktok_shop}       ${order_id}     order_status=112
    Call webhook tiktok                             ${order_id}             ${tiktok_shop}
    Kiểm tra đơn hàng trong DS đã xử lý             ${order_id}
    #    DS Đang giao
    Cập nhật đơn đặt hàng tiktok qua API            ${list_sku_san_pham}    ${tiktok_shop}       ${order_id}     order_status=121
    Call webhook tiktok                             ${order_id}             ${tiktok_shop}
    Kiểm tra đơn hàng trong DS Đang giao            ${order_id}
    # DS Đã giao
    Cập nhật đơn đặt hàng tiktok qua API            ${list_sku_san_pham}    ${tiktok_shop}       ${order_id}     order_status=122
    Call webhook tiktok                             ${order_id}             ${tiktok_shop}
    Kiểm tra đơn hàng trong DS Đã giao              ${order_id}

[Tiktok] Check hủy đơn chọn lý do hủy là Hết Hàng
    [Documentation]     1. Tạo đơn hàng tiktok có trạng thái  111 đồng bộ về tab chưa xử lý     2. Click button Hủy đơn.      3. Chọn lý do hủy " Hết hàng".     4.Nhấn xác nhận
    ...    EXPECT:    Đơn trên sàn chuyển sang tab đơn hủy. Tồn trên sàn cập nhật về 0
    [Tags]     KOL-8760    tiktok    system    dev   pos-api    order
    [Setup]     Kiểm tra hàng hóa KV đã được tạo      kol8760TIKTOK        8760 hủy đơn Tiktok là Hết Hàng
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok           ${tiktok_shop}     ${list_sku_san_pham}[0]     kol8760TIKTOK
    Thay đổi tồn của sản phẩm                               ${list_sku_san_pham}[0]
    Kiểm tra đồng bộ tồn kho trên tiktok thông qua API      ${tiktok_shop}     ${list_sku_san_pham}[0]     ${ton_moi}
    Tạo đơn đặt hàng Tiktok                                 ${list_sku_san_pham}
    Kiểm tra đơn hàng trong DS chưa xử lý                   ${order_id}
    # đã xử lý
    Click hủy đơn đặt hàng tiktok trên tab chưa xử lý       ${tiktok_shop}     ${tiktok_api_shop_id}    ${order_id}    seller_cancel_reason_out_of_stock
    Kiểm tra đơn hàng trong DS Đã hủy                       ${order_id}
    Kiểm tra đồng bộ tồn kho trên tiktok thông qua API      ${tiktok_shop}     ${list_sku_san_pham}[0]     0


gf55dsg5
    Click sẵn sàng giao với một đơn Tiktok     33400358
*** Keywords ***
