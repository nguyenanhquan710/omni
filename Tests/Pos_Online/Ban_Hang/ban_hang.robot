*** Settings ***
Resource           ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../Web/Pos_Online/Ban_hang_online/man_hinh_ban_hang.robot
Resource           ../../../Api/api_danhmuc_hanghoa.robot
Resource           ../../../Common/Lib/common_keywords.robot
Resource           ../../../Web/KiotViet/Hang_Hoa/danh_muc.robot
#Resource           ../../../Web/Free_Line/Hang_Hoa/danh_muc.robot
Resource           ../../../Common/Prepare/Hang_hoa/Sources/doitac.robot
Resource           ../../../Web/KiotViet/Giao_Dich/hoa_don.robot
Resource           ../../../Api/api_mhbh_dathang.robot
Suite Setup        Get BearerToken as suite variable    admin

*** Variables ***
${popup_goi_y_tim_kiem}                         //div[@class="output-complete"]/ul
${label_giam_gia_sp_sau_giam_gia}               //span[@class="ng-star-inserted"]
${lable_gia_sp_sau_giam_gia}                    //div[@ng-reflect-container-class="popover-discount popover-no-ar"]
${label_tong_giam_gia_hd}                       //label[text()='Tổng giảm giá']/following-sibling::div
${label_tong_tien_hang_hd}                      //div[contains(text(),' Tổng tiền hàng ')]/following-sibling::div
${label_giam_gia_hd}                            //div[contains(text(),'Giảm giá ')]/following-sibling::div
${label_kh_can_tra}                             //div[contains(text(),'Khách cần trả')]/following-sibling::div | //div[contains(text(),'Khách cần trả')]/following-sibling::h4

*** Test Cases ***
checkew943
    FOR    ${i}    IN RANGE     5
        Tạo hàng hoá tìm kiếm trên MHBH
    END

Tìm sản phẩm
    [Documentation]      - Check Chi tiết sản phẩm trong Danh sách kết quả tìm kiếm
                  ...    - Nhập tìm kiếm mã SP/ Tên SP đã bị xóa trên hệ thống
                  ...    - Nhập tìm kiếm mã SP/ Tên SP đã bị ngừng kinh doanh trên hệ thống
    [Tags]    dev   KOL-3761    pos
    Tạo hàng hoá tìm kiếm trên MHBH
    Đăng nhập quản lý trên Kiotviet                 ${web_url}          ${account}          ${password}
    Đi đến 'Bán hàng'
    Nhập tên hàng hoá cần tìm                                   Auto MHBH
    Kiểm tra DS HH trên popup gợi ý tìm kiếm        ${ten_hh}    ${ma_hh}
     ###tìm sản phẩm ngừng KD
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá      ${ten_hh}
    Click Ngừng kinh doanh
    Đi đến 'Bán hàng'
    Nhập tên hàng hoá cần tìm                                    ${ma_hh}
    Thông báo gợi ý tìm kiếm                        Không tìm thấy kết quả nào phù hợp
    Xoá hàng hoá KV qua API                         ${ma_hh}
    #Case 2 Tìm sản phẩm có đơn vị tính
    Kiểm tra hh tồn tại                             auto14587agdtDVT    #hàng nhiều thuộc tính
    Đi đến 'Bán hàng'
    Nhập tên hàng hoá cần tìm                           auto14587agdtDVT
    Kiểm tra DS HH trên popup gợi ý tìm kiếm            auto14587agdtDVT    Check HH đơn vị tính hộp   Check HH đơn vị tính cây    auto14587agdtDVT-1
    Tìm mặt hàng trên MHBH                              Check HH đơn vị tính
    Nhập số lượng hàng hoá trên hoá đơn                 2.25
    Kiểm tra kết quả tiền hàng khi nhập hàng hoá theo đơn vị đặc biệt    2.25
    #case 3: tìm sản phẩm có thuộc tính
    Kiểm tra hh tồn tại                                         Autoacfrtt2344        # hàng đơn vị tính
    Đi đến 'Bán hàng'
    Nhập tên hàng hoá cần tìm                                   Autoacfrtt2344
    Kiểm tra DS HH trên popup gợi ý tìm kiếm                    Autoacfrtt2344    Hàng thuộc tính auto 1 M    Hàng thuộc tính auto 1 L    Hàng thuộc tính auto 1 XL

    [Teardown]    run keywords     close browser
                  ...    AND    run keyword and ignore error      Xoá hàng hoá KV qua API     ${ma_hh}

Check các phương thức thanh toán
    [Tags]     dev    	KOL-4057    pos
    Đăng nhập quản lý trên Kiotviet                 ${web_url}          ${account}          ${password}
    #check thanh toán Tiền mặt bằng số tiền cần TT
    Tạo hàng hoá tìm kiếm trên MHBH
     ### check Thanh toán Chuyển khoản
    Đi đến 'Bán hàng'
    Tìm mặt hàng trên MHBH                  ${ten_hh}
    click tuỳ chỉnh hoá đơn
    Chọn phương thức thanh toán      Chuyển khoản
    Tính số tiền thừa trả khách     0
    ### check thanh toán Thẻ
    Chọn phương thức thanh toán      Thẻ
    Lấy tổng tiền hàng
    Tính số tiền thừa trả khách     0
    # thanh toán tiền mặt
    Chọn phương thức thanh toán      Tiền mặt
    Kiểm tra số tiền khách thanh toán
    Click Thanh toán hoá đơn
    Đi đến trang 'hoá đơn'
    Tìm hoá đơn đầu tiên trên mh hoá đơn
    Kiểm tra số tiền khách đã trả của đơn hàng trên hóa đơn      ${khach_thanh_toan}
    # #check thanh toán Tiền mặt khách trả nhiều hơn
    Đi đến 'Bán hàng'
    Tìm mặt hàng trên MHBH      ${ten_hh}
    click tuỳ chỉnh hoá đơn
    Chọn phương thức thanh toán      Tiền mặt
    Nhập số tiền Khách thanh toán       100000
    Tính số tiền thừa trả khách         100000
    # check KH thanh toán 1 phần
    Nhập số tiền Khách thanh toán       20000
    Tính số tiền thừa trả khách         20000
    Click Thanh toán hoá đơn
    Đi đến trang 'hoá đơn'
    Tìm hoá đơn đầu tiên trên mh hoá đơn
    Kiểm tra số tiền khách đã trả của đơn hàng trên hóa đơn      20000
    [Teardown]    run keywords      Xoá hàng hoá KV qua API       ${ma_hh}    AND    Xoá đơn hàng trên trang hoá đơn qua API     ${ma_hd}    AND    close browser

Tìm khách hàng
    [Tags]    dev    KOL-3762    pos
    Tạo KH qua API
    Đăng nhập quản lý trên Kiotviet                 ${web_url}          ${account}          ${password}
    Đi đến 'Bán hàng'
    Nhập tên KH vào ô tìm kiếm                      ${ma_kh}
    Kiểm tra popup gợi ý tìm kiếm KH                ${sdt}    ${ma_kh}
    #tìm khách hàng bị xoá khỏi hệ thống
    Xoá Kh đã tạo                                 ${sdt}
    Đi đến 'Bán hàng'
    Nhập tên KH vào ô tìm kiếm                      ${ma_kh}
    Thông báo gợi ý tìm kiếm                    Không tìm thấy kết quả nào phù hợp
    [Teardown]    run keywords     close browser
                  ...    AND    run keyword and ignore error      Xoá Kh đã tạo     ${sdt}

Check giảm giá hàng hóa
    [Tags]    dev    KOL-3763     pos
    Kiểm tra HH đã được tạo     hhMHBH789
    Đăng nhập quản lý trên Kiotviet                     ${web_url}          ${account}          ${password}
    Đi đến 'Bán hàng'
    Tìm mặt hàng trên MHBH                              ${ten_hh}
    #1. Tại popup giảm giá chọn giảm giá theo VNĐ, nhập giảm giá > Gía bán        # giá bán = 66k
    Click sửa giá sản phẩm
    Check giảm giá hàng hoá VND                         80000
    Kiểm tra hiển thị sau khi nhập giảm giá             -${gia_sp}    ${gia_ban}
    Xoá sản phẩm vừa tìm
    #2.    Giảm giá theo VNĐ, nhập giảm giá< giá bán
    Tìm mặt hàng trên MHBH                              ${ten_hh}
    Click sửa giá sản phẩm
    Check giảm giá hàng hoá VND                         20000
    Kiểm tra hiển thị sau khi nhập giảm giá             -20000    ${gia_ban}
    Xoá sản phẩm vừa tìm
    # Giảm giá theo %, nhập giảm giá> 100%
    Tìm mặt hàng trên MHBH                              ${ten_hh}
    Click sửa giá sản phẩm
    Check giảm giá hàng hoá %       200
    Kiểm tra hiển thị sau khi nhập giảm giá             -100    ${gia_ban}
    xoá sản phẩm vừa tìm
    #Giảm giá theo %, nhập giảm giá<100%
    Tìm mặt hàng trên MHBH                              ${ten_hh}
    Click sửa giá sản phẩm
    Check giảm giá hàng hoá %       20
    Kiểm tra hiển thị sau khi nhập giảm giá             -20    ${gia_ban}
    xoá sản phẩm vừa tìm
    [Teardown]     close browser

Check giảm giá hoá đơn
    [Tags]    dev    KOL-3764     pos
    Đăng nhập quản lý trên Kiotviet                 ${web_url}          ${account}          ${password}
    #case 1 Giảm giá theo VNĐ, nhập giảm giá < tổng tiền hàng
    Đi đến 'Bán hàng'
    Chọn hàng hoá trên MHBH                         3
    Click tuỳ chỉnh hoá đơn
    Click giảm giá hoá đơn
    Nhập giảm giá sản phẩm VND                      10000
    Check giảm giá hoá đơn theo VND                 10000
    #case 2: Giảm giá theo VNĐ, nhập giảm giá> tổng tiền hàng
    Đi đến 'Bán hàng'
    Chọn hàng hoá trên MHBH                         4
    Click tuỳ chỉnh hoá đơn
    Click giảm giá hoá đơn
    Nhập giảm giá sản phẩm VND                      60000000
    Check giảm giá hoá đơn theo VND                 60000000
    #case 3: Giảm giá đơn theo %, nhập giảm giá> 100%
    Đi đến 'Bán hàng'
    Chọn hàng hoá trên MHBH                         2
    Click tuỳ chỉnh hoá đơn
    Click giảm giá hoá đơn
    Nhập giảm giá sản phẩm %                        400
    Check giảm giá hoá đơn theo %                   400
    #case 4 Giảm giá đơn theo %, nhập giảm giá < 100%
    Đi đến 'Bán hàng'
    Chọn hàng hoá trên MHBH                         2
    Click tuỳ chỉnh hoá đơn
    Click giảm giá hoá đơn
    Nhập giảm giá sản phẩm %                        66
    Check giảm giá hoá đơn theo %                   66
    [Teardown]     close browser

Check giảm giá theo nhóm khách hàng
    [Tags]    dev    KOL-3765    pos
    Kiểm tra KH và nhóm KH giảm giá theo loại               %      AT nhóm 10%       10        0891558450
    Kiểm tra KH và nhóm KH giảm giá theo loại               VND    AT giam 20k     20000    0894514555
    Đăng nhập quản lý trên Kiotviet                         ${web_url}          ${account}          ${password}
    #case 1 "Check giảm giá theo nhóm KH Giam giá theo %"
    Đi đến 'Bán hàng'
    Chọn hàng hoá trên MHBH                                 2
    Tìm Khách hàng                                          0891558450
    Click tuỳ chỉnh hoá đơn
    Check giảm giá hoá đơn theo %                           10    giam_gia_khach_hang=yes
    #Case 2 Check giảm giá theo nhóm KH, Giam giá theo VND
    Đi đến 'Bán hàng'
    Chọn hàng hoá trên MHBH                                 4
    Tìm Khách hàng                                          0894514555
    Click tuỳ chỉnh hoá đơn
    Check giảm giá hoá đơn theo VND                         20000    giam_gia_khach_hang=yes
    # case 3 Khách thuộc nhiều nhóm KH được giảm giá
    Kiểm tra KH thuộc nhiều nhóm KH                         012354879    AT nhóm 10%     AT giam 20k
    Đi đến 'Bán hàng'
    Chọn hàng hoá trên MHBH                                 3
    Tìm Khách hàng                                          012354879
    Click tuỳ chỉnh hoá đơn
    #check tự động chọn nhóm 1 (AT nhóm 10%)
    Check giảm giá hoá đơn theo %                           10    giam_gia_khach_hang=yes
    #check tuỳ chọn giảm giá theo nhóm
    Click giảm giá hoá đơn
    Tuỳ chọn giảm giá theo nhóm KH                          AT giam 20k
    Check giảm giá hoá đơn theo VND                         20000    #giam_gia_khach_hang=yes
    [Teardown]    close browser

Check validate khách hàng khi tạo đơn
    [Tags]    dev    KOL-3766       pos
    Đăng nhập quản lý trên Kiotviet                         ${web_url}          ${account}          ${password}
    #case 1 "Đơn hàng đang trống"
    Đi đến 'Bán hàng'
    Click Thanh toán hoá đơn
    Check nội dung mesage                                   Phiếu hàng đang trống
    #Case 2: hàng hoá trong đơn chưa nhập số lượng
    Chọn hàng hoá trên MHBH                                 1
    Nhập số lượng hàng hoá trên hoá đơn                     0
    Click Thanh toán hoá đơn
    Check nội dung mesage                                   Hàng hóa ${list_sp}[0] chưa nhập số lượng
    # case 3 Khách hàng ngừng kinh doanh
    nhập số lượng hàng hoá trên hoá đơn                     2
    Tạo KH qua API
    Tìm Khách hàng                                          ${sdt}
    Ngừng hoạt động KH qua API                              ${sdt}
    Click Thanh toán hoá đơn
    Check nội dung mesage                                   Khách hàng MHBN KH ${ma_kh} đã bị ngừng kinh doanh
    Xoá Kh đã tạo                                           ${sdt}
    Xoá sản phẩm vừa tìm
    #case 4 Khách hàng đã bị xóa
    Đi đến 'Bán hàng'
    Chọn hàng hoá trên MHBH                                 1
    Tạo KH qua API
    Tìm Khách hàng                                          ${sdt}
    Xoá Kh đã tạo                                           ${sdt}
    Click Thanh toán hoá đơn
    Check nội dung mesage                                   Khách hàng MHBN KH ${ma_kh} đã bị xoá
    Xoá sản phẩm vừa tìm
    [Teardown]     close browser

Check Tạo đơn thành công
    [Tags]    dev    KOL-3767    pos
    Đăng nhập quản lý trên Kiotviet                         ${web_url}          ${account}          ${password}
    #case 1 Tạo đơn không có khách hàng
    Đi đến 'Bán hàng'
    Chọn hàng hoá trên MHBH                                 1
    Click Thanh toán hoá đơn
    Đi đến trang 'hoá đơn'
    Tìm hoá đơn đầu tiên trên MH hoá đơn
    Kiểm tra giá trị tên khách hàng trên hóa đơn            Khách lẻ
    Xoá đơn hàng trên trang hoá đơn qua API                             ${ma_hd}
    #case 2 Tạo đơn có khách hàng, có giảm giá hàng hoá và giảm giá đơn hàng, ghi chú đơn hàng
    Đi đến 'Bán hàng'
    Chọn hàng hoá trên MHBH             1
    Click sửa giá sản phẩm
    Check giảm giá hàng hoá VND                             1000
    Tìm Khách hàng                                          0891558450     # KH nằm trong nhóm giảm giá
    Nhập ghi chú đơn hàng                                   đơn hàng automation check ghi chú
    Lấy tổng tiền hàng
    Click Thanh toán hoá đơn
    Đi đến trang 'hoá đơn'
    # kiểm tra thông tin
    Tìm hoá đơn đầu tiên trên MH hoá đơn
    Kiểm tra giá trị tên khách hàng trên hóa đơn            KH000006 - AUTO CRE API WhDin
    Kiểm tra ghi chú trên hoá đơn                           đơn hàng automation check ghi chú
    Kiểm tra tổng giá của đơn hàng trên hóa đơn             ${tien_hang}
    [Teardown]     run keywords    close browser    AND    Xoá đơn hàng trên trang hoá đơn qua API      ${ma_hd}

*** Keywords ***
Kiểm tra kết quả tiền hàng khi nhập hàng hoá theo đơn vị đặc biệt
    [Arguments]     ${don_vi}
    FOR    ${i}    IN RANGE     3
        Lấy tổng tiền hàng
        ${gia_1_sp}    get text      (${lable_gia_sp_sau_giam_gia})[1]
        ${gia_1_sp}    remove string      ${gia_1_sp}    ,
        ${gia_sp}    evaluate    ${gia_1_sp}*${don_vi}
        ${gia_sp}    convert to integer    ${gia_sp}
        ${gia_sp}    format price    ${gia_sp}
        should be equal as strings    ${tien_hang}    ${gia_sp}
    END

Tính số tiền thừa trả khách
    [Arguments]    ${khach_thanh_toan}=0
    ${tong_tien_hang}    Wait Element And Get Text     ${label_tong_tien_hang_hd}
    ${tong_tien_hang}    remove string     ${tong_tien_hang}    ,
    ${tien_thua}    evaluate      ${khach_thanh_toan}-${tong_tien_hang}
    ${tien_thua}    format vnd price     ${tien_thua}
    ${tien_thua_ui}    wait element and get text     ${label_tien_thua_tra_kh}
    should be equal as strings     ${tien_thua}    ${tien_thua_ui}

Kiểm tra số tiền khách thanh toán
    FOR    ${i}    IN RANGE    3
        ${khach_can_tra}    Wait Element And Get Text      ${label_kh_can_tra}
        ${khach_thanh_toan}    get value    ${textbox_tien_khach_tt}
        ${check}    run keyword and return status      should be equal as strings     ${khach_can_tra}    ${khach_thanh_toan}
        exit for loop if    ${check}
        sleep    2s
        run keyword if    '${i}'=='2'  fail     Không lấy được số tiền khách thanh toán
    END
    set test variable      ${khach_thanh_toan}

Kiểm tra hh tồn tại
    [Arguments]      ${product_code}
    ${pr_id}    Get product ID      ${product_code}
    run keyword if      '${pr_id}'=='0'    fail      Hàng hoá '${product_code}' chưa được tạo

Lấy tổng tiền hàng
    ${tien_hang}    Wait element and get text    ${label_kh_can_tra}
    set test variable     ${tien_hang}    ${tien_hang}

Tuỳ chọn giảm giá theo nhóm KH
    [Arguments]    ${ten_nhom_kh}
    Wait Element And Click    //span[contains(text(),'${ten_nhom_kh}')]

Kiểm tra KH thuộc nhiều nhóm KH
    [Arguments]    ${sdt_kh}    @{ten_nhom_kh}
    ${get_id_kh}   ${get_ma_kh}    Get customer id and code by number phone thr API    ${sdt_kh}
    run keyword if     '${get_id_kh}'=='0'    Tạo KH thuộc nhiều nhóm Kh qua API    ${sdt_kh}    @{ten_nhom_kh}

Kiểm tra KH và nhóm KH giảm giá theo loại
    [Arguments]    ${loai_giam_gia}    ${ten_nhom_kh}    ${nhap_giam_gia}    ${sdt_kh}        #loại giảm giá % hoặc VND, ${nhap_giam_gia} = 10000 VND hay 10 %
    ${check}    run keyword and return status    Lấy ID nhóm KH qua API    ${ten_nhom_kh}
    run keyword if     '${check}'=='False'    Tạo nhóm KH có khuyến mại qua API    ${ten_nhom_kh}    ${loai_giam_gia}     ${nhap_giam_gia}
    ${get_id_kh}   ${get_ma_kh}    Get customer id and code by number phone thr API    ${sdt_kh}
    run keyword if     '${get_id_kh}'=='0'    Tạo KH với nhóm KH qua API     ${ten_nhom_kh}    ${sdt_kh}

Check giảm giá hoá đơn theo %
    [Arguments]    ${phan_tram}    ${giam_gia_khach_hang}=no
    ${phan_tram}    set variable if    ${phan_tram}>100    100     ${phan_tram}
    ${giam_gia}    evaluate     ((${phan_tram}/100)*${tong_tien_hh})
    ${giam_gia}    round_number    ${giam_gia}    0
    ${giam_gia}    convert to integer      ${giam_gia}
    ${giam_gia_vnd}     format vnd price     ${giam_gia}
    run keyword if    '${giam_gia_khach_hang}'=='no'    wait until keyword succeeds      3x    2s    element should contain    ${label_tong_giam_gia_hd}    ${giam_gia_vnd}
    wait until keyword succeeds     3x    1s    element should contain      //div[contains(text(),'Giảm giá (${phan_tram}%)')]/following-sibling::div    ${giam_gia_vnd}
    ${kh_can_tra_raw}    evaluate     ${tong_tien_hh}-${giam_gia}
    ${kh_can_tra_raw}    format vnd price      ${kh_can_tra_raw}
    ${kh_can_tra}    set variable if      '${giam_gia}'!='0'    ${kh_can_tra_raw}    0
    element should contain     ${label_kh_can_tra}     ${kh_can_tra}

Chọn hàng hoá trên MHBH
    [Arguments]      ${so_luong_hh}
    ${list_sp}    ${list_gia_ban}    Chọn hàng hoá trên màn hình bán hàng       ${so_luong_hh}
    #Tính tổng tiền hàng
    ${tong_tien}    set variable    0
    FOR    ${i}    IN     @{list_gia_ban}
        ${i}    remove string    ${i}    ,
        ${tong_tien}    evaluate      ${tong_tien}+${i}
    END
    set test variable    ${tong_tien_hh}    ${tong_tien}
    set test variable    ${list_sp}    ${list_sp}

Check giảm giá hoá đơn theo VND
    [Arguments]      ${giam_gia}    ${giam_gia_khach_hang}=no
    ${giam_gia}    set variable if      ${giam_gia}>${tong_tien_hh} and '${giam_gia_khach_hang}'=='no'      ${tong_tien_hh}    ${giam_gia}
    ${giam_gia_vnd}    format vnd price      ${giam_gia}
    ${tong_tien_hh_vnd}    format vnd price      ${tong_tien_hh}
    ${giam_gia_vnd}     set variable if      '${giam_gia}'!='0'    ${giam_gia_vnd}    ${tong_tien_hh_vnd}
    run keyword if    '${giam_gia_khach_hang}'=='no'    wait until keyword succeeds      3x    2s    element should contain     ${label_tong_giam_gia_hd}     ${giam_gia_vnd}
    #KIỂM tra tổng tiền hàng
    ${tong_tien_hang}    wait element and get text      ${label_tong_tien_hang_hd}
    should be equal as strings      ${tong_tien_hh_vnd}    ${tong_tien_hang}
    wait until keyword succeeds      3x    1s    element should contain     ${label_giam_gia_hd}     ${giam_gia_vnd}
    ${kh_can_tra_raw}    evaluate     ${tong_tien_hh}-${giam_gia}
    ${kh_can_tra_raw}    format vnd price      ${kh_can_tra_raw}
    ${kh_can_tra}    set variable if      '${giam_gia}'!='0' and '${giam_gia_khach_hang}'=='no'    ${kh_can_tra_raw}    0
    element should contain     ${label_kh_can_tra}     ${kh_can_tra}

Check giảm giá hàng hoá %
    [Arguments]      ${phan_tram}
    Nhập giảm giá sản phẩm %      ${phan_tram}
    ${gia_sp}    wait until keyword succeeds      3x    2s    get element attribute      ${textbox_don_gia_hh}    ng-reflect-model
    ${result}    evaluate     ((${phan_tram}/100)*${gia_sp})-${gia_sp}
    ${result1}    evaluate     ${gia_sp}-((${phan_tram}/100)*${gia_sp})
    ${result}    convert to integer      ${result}
    ${result1}     convert to integer     ${result1}
    ${gia_ban}    set variable if    ${result}>0      0
                ...    ${result}<0     ${result1}
                ...     ${result}==0     0
    wait until keyword succeeds      3x    2s    seleniumlibrary.element attribute value should be      ${textbox_gia_ban_hh}    ng-reflect-model    ${gia_ban}
    set test variable      ${gia_ban}
    set test variable      ${gia_sp}
    ${da_giam_gia}    evaluate      ${gia_sp}-${gia_ban}
    ${da_giam_gia}    set test variable     ${da_giam_gia}

Check giảm giá hàng hoá VND
    [Arguments]      ${giam_gia}
    Nhập giảm giá sản phẩm VND    ${giam_gia}
    ${gia_sp}    wait until keyword succeeds      3x    2s    get element attribute      ${textbox_don_gia_hh}    ng-reflect-model
    ${result}    evaluate     ${giam_gia}-${gia_sp}
    ${result1}    evaluate     ${gia_sp}-${giam_gia}
    ${gia_ban}    set variable if    ${result}>0      0
                ...    ${result}<0     ${result1}
                ...     ${result}==0     0
    wait until keyword succeeds      3x    2s    seleniumlibrary.element attribute value should be      ${textbox_gia_ban_hh}    ng-reflect-model    ${gia_ban}
    set test variable      ${gia_ban}
    set test variable      ${gia_sp}

Kiểm tra hiển thị sau khi nhập giảm giá
    [Arguments]    ${giam_gia}    ${gia_sp}
    ${giam_gia}    format vnd price      ${giam_gia}
    ${gia_sp}       format vnd price      ${gia_sp}
    wait element and click      ${textbox_tim_mat_hang}
    ${check_giam_gia}    wait element and get text      ${label_giam_gia_sp_sau_giam_gia}
    ${check_gia_ban}        wait element and get text    ${lable_gia_sp_sau_giam_gia}
    should be equal as strings      ${giam_gia}    ${check_giam_gia}
    should be equal as strings      ${gia_sp}    ${check_gia_ban}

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
    [Arguments]      ${ten_hh}    ${ma_hh}    @{check_msg}
    ${res}    Wait Element And Get Text    ${popup_goi_y_tim_kiem}
    Log    ${res}
    ${lght}    get line count    ${res}
    should contains    ${res}    Tồn:     ${ten_hh}    ${ma_hh}    @{check_msg}

Tạo hàng hoá tìm kiếm trên MHBH
    ${ma_hh}     generate random string      6      [LETTERS][NUMBERS]
    ${ten_hh}    generate random string      5      [LETTERS][NUMBERS]
    set test variable                               ${ma_hh}        auto${ma_hh}
    set test variable                               ${ten_hh}       Auto MHBH ${ten_hh}
    Tạo hàng hoá KV trên trang Danh mục qua API     ${ma_hh}        ${ten_hh}    auto_test    90000    22222    111
