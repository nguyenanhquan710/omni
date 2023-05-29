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
    Thiết lập tích điểm hóa đơn         ${true}        ${false}
    Kiểm tra CTKM mua hàng theo số lượng KM tặng thêm % tích điểm     CTKM20467 KM hàng hóa tặng điểm (mua 3 tặng 40% điểm)      CTKM20467     3     40
    Lấy thông tin lịch sử tích điểm của khách hàng      ${page_id_facebook}    ${social_id}
    Kiểm tra hàng hóa KV đã được tạo                    KOL20467HDTD     KOL-20467 hh tích điểm hd 1111      gia_ban=70000    ton=2000

gghhyt
    Thiết lập Đối tác tích điểm hàng hóa      10000    1