*** Settings ***
Resource          khuyen_mai_hoa_don_kw.robot

Suite Setup        Login qua API
*** Variables ***
${page_id_facebook}         101837475110575
${social_id}                8968027713271419
${ma_hh_kv}                 hh_km_mua_hang_tang_diem
*** Test Cases ***
[Tạo hóa đơn] Hàng hóa nằm trong CTKM là hàng hóa thuộc nhóm hàng cha được tích điểm ( số điểm > 0) - trường hợp có nhiều dòng
    [Documentation]
    [Tags]    KOL-20467    smoke    system    api-mobile    pro    live    dev     facebook
    Thiết lập Đối tác tích điểm hàng hóa                                ${true}        10000
    Kiểm tra CTKM mua hàng theo số lượng KM tặng thêm % tích điểm       CTKM20467 KM hàng hóa tặng điểm (mua 3 tặng 40% điểm)      CTKM20467     3     40
    Lấy lịch sử tích điểm của khách hàng trước khi đặt hàng                      ${page_id_facebook}    ${social_id}
    Kiểm tra hàng hóa KV đã được tạo                                    KOL20467HDTD     KOL-20467 hh tích điểm hd 1111     gia_ban=70000    ton=2000     is_reward_point=true
    Tạo hóa đơn nằm trong CTKM là hàng hóa thuộc nhóm hàng cha được tích điểm               ${page_id_facebook}      ${social_id}     KOL20467HDTD     3        CTKM20467
    Tính điểm tích điểm cho hàng hóa sau khi bán hàng                   KOL20467HDTD     3     CTKM20467
    So sánh lịch sử tích điểm sau khi tạo hóa đơn                       ${page_id_facebook}    ${social_id}     ${ma_hoa_don}    ${ls_tich_diem_1}    ${diem_tich_diem}
    Kiểm tra chi tiết hóa đơn vừa tạo                                   ${ma_hoa_don}     "PromotionInfo":"CTKM20467 KM hàng hóa tặng điểm (mua 3 tặng 40% điểm)
    ...     Mua 3 KOL-20467 hh tích điểm hd 1111 được cộng 40% điểm

[Tạo hóa đơn] Hàng hóa nằm trong CTKM là hàng đơn vị tính - Điểm tặng không nhân theo SL mua ( cộng % điểm)
#
gghhyt
    So sánh lịch sử tích điểm sau khi tạo hóa đơn
    ...    ${page_id_facebook}     ${social_id}      HDFBP001613     #${ls_tich_diem_1}    ${diem_tich_diem}