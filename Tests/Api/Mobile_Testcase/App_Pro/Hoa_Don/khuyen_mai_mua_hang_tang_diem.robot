*** Settings ***
Resource          khuyen_mai_hoa_don_kw.robot

Suite Setup        Login qua API
*** Variables ***
${page_id_facebook}         101837475110575
${social_id}                8968027713271419
${ma_hh_kv}                 hh_km_mua_hang_tang_diem
*** Test Cases ***
[Tạo hóa đơn] Hàng hóa nằm trong CTKM là hàng hóa thuộc nhóm hàng cha được tích điểm ( số điểm > 0) - trường hợp có nhiều dòng
    [Documentation]    Tích điểm HH (không nhân đôi theo số lượng mua) = Điểm thưởng hàng hóa * số lượng hàng hóa + (Điểm thưởng hàng hóa * số lượng hàng hóa *phần trăm điểm thưởng)
    [Tags]    KOL-20467    smoke    system    api-mobile    pro    live    dev     facebook
    Thiết lập Đối tác tích điểm hàng hóa                                ${true}        10000
    Kiểm tra CTKM mua hàng theo số lượng KM tặng thêm % tích điểm       CTKM20467 KM hàng hóa tặng điểm (mua 3 tặng 40% điểm)      CTKM20467     3     40
    Lấy lịch sử tích điểm của khách hàng trước khi đặt hàng                      ${page_id_facebook}    ${social_id}
    Kiểm tra hàng hóa KV đã được tạo                                    KOL20467HDTD     KOL-20467 hh tích điểm hd 1111     gia_ban=70000    ton=2000     is_reward_point=true
    Tạo hóa đơn nằm trong CTKM là hàng hóa thuộc nhóm hàng cha được tích điểm               ${page_id_facebook}      ${social_id}     KOL20467HDTD     3        CTKM20467
    Tính điểm tích điểm theo % cho hàng hóa sau khi bán hàng                   KOL20467HDTD     3     CTKM20467
    So sánh lịch sử tích điểm sau khi tạo hóa đơn                       ${page_id_facebook}    ${social_id}     ${ma_hoa_don}    ${ls_tich_diem_1}    ${diem_tich_diem}
    Kiểm tra chi tiết hóa đơn vừa tạo                                   ${ma_hoa_don}     "PromotionInfo":"CTKM20467 KM hàng hóa tặng điểm (mua 3 tặng 40% điểm)
    ...     Mua 3 KOL-20467 hh tích điểm hd 1111 được cộng 40% điểm

[Tạo hóa đơn] Hàng hóa nằm trong CTKM là hàng đơn vị tính - Điểm tặng không nhân theo SL mua ( cộng % điểm)
    [Documentation]    Tích điểm HH (không nhân đôi theo số lượng mua) = Điểm thưởng hàng hóa * số lượng hàng hóa + (Điểm thưởng hàng hóa * số lượng hàng hóa *phần trăm điểm thưởng)
    [Tags]    KOL-20469    smoke    system    api-mobile    pro    live    dev     facebook
    Kiểm tra hàng hóa Đơn vị tính KV đã được tạo                        20469DVT20469     ĐVT 01 20469     auto_test            85000   50000   2000    cái
    ...    Hộp     10    is_reward_point=true
    Kiểm tra CTKM mua hàng theo số lượng KM tặng thêm % tích điểm       CTKM20467 KM hàng hóa tặng điểm (mua 3 tặng 40% điểm)      CTKM20467     3     40
    Lấy lịch sử tích điểm của khách hàng trước khi đặt hàng                      ${page_id_facebook}    ${social_id}
    Tạo hóa đơn nằm trong CTKM là hàng hóa thuộc nhóm hàng cha được tích điểm               ${page_id_facebook}      ${social_id}     20469DVT20469     3        CTKM20467
    Tính điểm tích điểm theo % cho hàng hóa sau khi bán hàng                   20469DVT20469     3     CTKM20467
    So sánh lịch sử tích điểm sau khi tạo hóa đơn                       ${page_id_facebook}    ${social_id}     ${ma_hoa_don}    ${ls_tich_diem_1}    ${diem_tich_diem}
    Kiểm tra chi tiết hóa đơn vừa tạo                                   ${ma_hoa_don}     "PromotionInfo":"CTKM20467 KM hàng hóa tặng điểm (mua 3 tặng 40% điểm)
    ...    Mua 3 ĐVT 01 20469 (cái) được cộng 40% điểm

[Tạo hóa đơn] Hàng hóa nằm trong CTKM là hàng hóa thường - điểm tặng không nhân theo SL mua ( cộng điểm)
    [Tags]    KOL-20470    smoke    system    api-mobile    pro    live    dev     facebook
    Kiểm tra CTKM mua hàng theo số lượng KM tặng thêm cộng điểm tích điểm   CTKM KOL 20470 Tặng điểm không nhân theo SL     CTKM20470     2     6
    Kiểm tra hàng hóa KV đã được tạo                                        KOL20467HDTD     KOL-20467 hh tích điểm hd 1111     gia_ban=70000    ton=2000     is_reward_point=true
    Lấy lịch sử tích điểm của khách hàng trước khi đặt hàng                      ${page_id_facebook}    ${social_id}
    Tạo hóa đơn được tặng điểm cho hàng hóa thường                          ${page_id_facebook}      ${social_id}     KOL20467HDTD     2     CTKM20470
    Tính điểm tích điểm theo điểm cộng cho hàng hóa sau khi bán hàng        KOL20467HDTD     2     CTKM20470
    So sánh lịch sử tích điểm sau khi tạo hóa đơn                       ${page_id_facebook}    ${social_id}     ${ma_hoa_don}    ${ls_tich_diem_1}    ${diem_tich_diem}
    Kiểm tra chi tiết hóa đơn vừa tạo                                   ${ma_hoa_don}     "PromotionInfo":"CTKM KOL 20470 Tặng điểm không nhân theo SL
    ...    Mua 2 KOL-20467 hh tích điểm hd 1111 được cộng 6 điểm

[Tạo hóa đơn] Hàng hóa nằm trong CTKM là hàng hóa thuộc nhóm hàng con được tích điểm - CTKM điểm tặng nhân theo SL mua (cộng % điểm)
    [Documentation]     Điểm thưởng hàng hóa * số lượng hàng hóa + (Điểm thưởng hàng hóa * số lượng hàng hóa *phần trăm điểm thưởng)
#    [Tags]    KOL-20471    smoke    system    api-mobile    pro    live    dev     facebook
    #### ĐANG GẶP LỖI: nhân đôi theo số lượng mua điểm cộng = Không nhân đôi theo số lượng mua
    Thiết lập Đối tác tích điểm hàng hóa                                ${true}        10000
    Kiểm tra CTKM mua hàng theo số lượng KM tặng thêm % tích điểm       CTKM KOL-20471 tặng 15 % điểm có nhân theo số lượng mua      CTKM20471     2    15     is_fixed_quantity=false
    Lấy lịch sử tích điểm của khách hàng trước khi đặt hàng                      ${page_id_facebook}    ${social_id}
    Kiểm tra hàng hóa KV đã được tạo                                    KOL20467HDTD     KOL-20467 hh tích điểm hd 1111     gia_ban=70000    ton=2000     is_reward_point=true
    Tạo hóa đơn nằm trong CTKM là hàng hóa thuộc nhóm hàng cha được tích điểm               ${page_id_facebook}      ${social_id}     KOL20467HDTD     4       CTKM20471
#    Tính điểm tích điểm theo % cho hàng hóa sau khi bán hàng                   KOL20467HDTD     3     CTKM20467
#    So sánh lịch sử tích điểm sau khi tạo hóa đơn                       ${page_id_facebook}    ${social_id}     ${ma_hoa_don}    ${ls_tich_diem_1}    ${diem_tich_diem}
#    Kiểm tra chi tiết hóa đơn vừa tạo                                   ${ma_hoa_don}     "PromotionInfo":"CTKM20467 KM hàng hóa tặng điểm (mua 3 tặng 40% điểm)
#    ...     Mua 3 KOL-20467 hh tích điểm hd 1111 được cộng 40% điểm


[Tạo hóa đơn] Hàng hóa nằm trong CTKM có số điểm = 0 - CTKM điểm tặng nhân theo SL mua (cộng điểm)
#    [Tags]    KOL-20472    smoke    system    api-mobile    pro    live    dev     facebook
    Thiết lập Đối tác tích điểm hàng hóa                                ${true}        10000
    Kiểm tra CTKM mua hàng theo số lượng KM tặng thêm cộng điểm tích điểm   CTKM KOL 20472 KM cộng điểm có nhân theo SL mua    CTKM20472     1     5     is_fixed_quantity=false
    Kiểm tra hàng hóa KV đã được tạo                                        KOL20467HDTD     KOL-20467 hh tích điểm hd 1111     gia_ban=70000    ton=2000     is_reward_point=true
    Lấy lịch sử tích điểm của khách hàng trước khi đặt hàng                      ${page_id_facebook}    ${social_id}
    Tạo hóa đơn được tặng điểm cho hàng hóa thường                          ${page_id_facebook}      ${social_id}     KOL20467HDTD     5     CTKM20472
#    Tính điểm tích điểm theo điểm cộng cho hàng hóa sau khi bán hàng        KOL20467HDTD     2     CTKM20470
#    So sánh lịch sử tích điểm sau khi tạo hóa đơn                       ${page_id_facebook}    ${social_id}     ${ma_hoa_don}    ${ls_tich_diem_1}    ${diem_tich_diem}
#    Kiểm tra chi tiết hóa đơn vừa tạo                                   ${ma_hoa_don}     "PromotionInfo":"CTKM KOL 20470 Tặng điểm không nhân theo SL
#    ...    Mua 2 KOL-20467 hh tích điểm hd 1111 được cộng 6 điểm

[Tạo hóa đơn] Áp dụng gộp CTKM mua hàng tặng x điểm + mua hàng tặng % điểm
    [Tags]    KOL-20480    smoke    system    api-mobile    pro    live    dev     facebook
    Thiết lập Đối tác tích điểm hàng hóa                                ${true}        10000
    Kiểm tra CTKM mua hàng theo số lượng KM tặng thêm cộng điểm tích điểm   CTKM KOL 20472 KM cộng điểm có nhân theo SL mua    CTKM20472     1     5     is_fixed_quantity=false
    Kiểm tra CTKM mua hàng theo số lượng KM tặng thêm % tích điểm           CTKM20467 KM hàng hóa tặng điểm (mua 3 tặng 40% điểm)      CTKM20467     3     40
    Kiểm tra hàng hóa KV đã được tạo                                        KOL20467HDTD     KOL-20467 hh tích điểm hd 1111     gia_ban=70000    ton=2000     is_reward_point=true
    Lấy lịch sử tích điểm của khách hàng trước khi đặt hàng                      ${page_id_facebook}    ${social_id}
    Tạo hóa đơn được tặng điểm theo điểm cộng + % cho hàng hóa thường                          ${page_id_facebook}      ${social_id}     KOL20467HDTD     5     CTKM20472     CTKM20467
#    So sánh lịch sử tích điểm sau khi tạo hóa đơn                       ${page_id_facebook}    ${social_id}     ${ma_hoa_don}    ${ls_tich_diem_1}    ${diem_tich_diem}
#    Kiểm tra chi tiết hóa đơn vừa tạo                                   ${ma_hoa_don}     "PromotionInfo":"CTKM KOL 20470 Tặng điểm không nhân theo SL
#    ...    Mua 2 KOL-20467 hh tích điểm hd 1111 được cộng 6 điểm

[Tạo hóa đơn] Áp dụng gộp CTKM giá bán theo số lượng mua + CTKM tích điểm
    [Tags]       KOL-20481    smoke    system    api-mobile    pro    live    dev     facebook
    Thiết lập Đối tác tích điểm hàng hóa                                ${true}        10000
    Kiểm tra CTKM mua hàng theo số lượng KM tặng thêm cộng điểm tích điểm   CTKM KOL 20470 Tặng điểm không nhân theo SL     CTKM20470     2     6     is_fixed_quantity=true
    Kiểm tra tồn tại CTKM giảm tiền theo số lượng mua                       KMHH KOL-18963 giảm vnđ theo sl mua       3      2000
    Kiểm tra hàng hóa KV đã được tạo                                        KOL20467HDTD     KOL-20467 hh tích điểm hd 1111     gia_ban=70000    ton=2000     is_reward_point=true
    Lấy lịch sử tích điểm của khách hàng trước khi đặt hàng                      ${page_id_facebook}    ${social_id}
    Tạo hóa đơn Áp dụng gộp CTKM giá bán theo số lượng mua + CTKM tích điểm                          ${page_id_facebook}      ${social_id}     KOL20467HDTD     5     KMHH KOL-18963 giảm vnđ theo sl mua    CTKM20470
    Tính điểm tích điểm theo điểm cộng cho hàng hóa sau khi bán hàng        KOL20467HDTD     5     CTKM20470
    So sánh lịch sử tích điểm sau khi tạo hóa đơn                       ${page_id_facebook}    ${social_id}     ${ma_hoa_don}    ${ls_tich_diem_1}    ${diem_tich_diem}
    Kiểm tra chi tiết hóa đơn vừa tạo                                   ${ma_hoa_don}     "PromotionInfo":"CTKM KOL 20470 Tặng điểm không nhân theo SL
    ...    Mua 5 KOL-20467 hh tích điểm hd 1111 được cộng 6 điểm      Mua 5 KOL-20467 hh tích điểm hd 1111 giảm giá 2000

[Tạo hóa đơn] Áp dụng gộp CTKM tặng hàng + CTKM tích điểm
    [Tags]     KOL-20482    smoke    system    api-mobile    pro    live    dev     facebook
    Kiểm tra hàng hóa KV đã được tạo                                        KOL19623hh19623     hh test KM tặng hàng 111     gia_ban=240000
    Kiểm tra hàng hóa KV đã được tạo                                        KOL20467HDTD     KOL-20467 hh tích điểm hd 1111     gia_ban=70000    ton=2000     is_reward_point=true
    Thiết lập Đối tác tích điểm hàng hóa                                    ${true}        10000
    Lấy lịch sử tích điểm của khách hàng trước khi đặt hàng                      ${page_id_facebook}    ${social_id}
    Kiểm tra CTKM mua hàng theo số lượng KM tặng thêm cộng điểm tích điểm   CTKM KOL 20470 Tặng điểm không nhân theo SL     CTKM20470     2     6     is_fixed_quantity=true
    Kiểm tra chương trình khuyến mại mua hàng tặng hàng theo nhóm hh        CTKM 19342 MOBILE tặng hh theo nhóm      KOL1934200001
    Tạo hóa đơn Áp dụng gộp CTKM tặng hàng + CTKM tích điểm                 ${page_id_facebook}      ${social_id}     KOL20467HDTD     3
    ...    KOL19623hh19623     1     KOL1934200001     CTKM20470
    Tính điểm tích điểm theo điểm cộng cho hàng hóa sau khi bán hàng        KOL20467HDTD     3     CTKM20470
    So sánh lịch sử tích điểm sau khi tạo hóa đơn                       ${page_id_facebook}    ${social_id}     ${ma_hoa_don}    ${ls_tich_diem_1}    ${diem_tich_diem}
    Kiểm tra chi tiết hóa đơn vừa tạo                                   ${ma_hoa_don}     "PromotionInfo":"CTKM KOL 20470 Tặng điểm không nhân theo SL
    ...    Mua 3 KOL-20467 hh tích điểm hd 1111 tặng 1 hh test KM tặng hàng 111      Mua 3 KOL-20467 hh tích điểm hd 1111 được cộng 6 điểm

[Tạo hóa đơn] Áp dụng gộp CTKM giảm giá hàng + CTKM tích điểm
    [Tags]    KOL-20483    smoke    system    api-mobile    pro    live    dev     facebook
    Thiết lập Đối tác tích điểm hàng hóa                                                    ${true}        10000
    Kiểm tra CTKM hóa đơn giảm giá hàng theo VNĐ khi tổng tiền hàng thỏa mãn điều kiện      CTKM-19588 giảm giá hàng vnđ     CTKM19588     230000    4000
    Kiểm tra CTKM mua hàng theo số lượng KM tặng thêm cộng điểm tích điểm                   CTKM KOL 20470 Tặng điểm không nhân theo SL     CTKM20470     2     6     is_fixed_quantity=true
    Lấy lịch sử tích điểm của khách hàng trước khi đặt hàng                 ${page_id_facebook}    ${social_id}
    Kiểm tra hàng hóa KV đã được tạo                                        KOL20483KM145     hh test KM giảm giá 20483     gia_ban=15000
    Kiểm tra hàng hóa KV đã được tạo                                        KOL20483HDTD     KOL-20483 hh tích điểm02 025656    gia_ban=170000    ton=2000     is_reward_point=true
    Tạo hóa đơn áp dụng gộp CTKM hóa đơn giảm giá hàng + CTKM tích điểm     ${page_id_facebook}      ${social_id}     KOL20483HDTD     2
    ...    KOL20483KM145     1    CTKM19588     CTKM20470
    Tính điểm tích điểm theo điểm cộng cho hàng hóa sau khi bán hàng        KOL20483HDTD     2     CTKM20470
    So sánh lịch sử tích điểm sau khi tạo hóa đơn                           ${page_id_facebook}    ${social_id}     ${ma_hoa_don}    ${ls_tich_diem_1}    ${diem_tich_diem}
    Kiểm tra chi tiết hóa đơn vừa tạo                                       ${ma_hoa_don}     "PromotionInfo":"CTKM KOL 20470 Tặng điểm không nhân theo SL
    ...    Mua 3 KOL-20467 hh tích điểm hd 1111 tặng 1 hh test KM tặng hàng 111      Mua 3 KOL-20467 hh tích điểm hd 1111 được cộng 6 điểm