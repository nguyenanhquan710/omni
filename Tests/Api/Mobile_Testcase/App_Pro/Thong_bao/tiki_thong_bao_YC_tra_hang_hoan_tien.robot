*** Settings ***
Library             ../../../../../Common/Lib/authorize.py
Resource            ket_noi_quan_ly_fanpage_kw.robot
Resource            ../../../../../Api/Mobile/api_facebook_hoi_thoai.robot
Resource            ../../../../../Api/Mobile/api_khach_hang.robot
Resource            ../../../../../Api/api_khachhang.robot
Test Setup          Set bearer token cho testcase mobile

*** Variables ***
${page_id}                      102336728901336
${page_name}                    U là trời.
${id_user_fb}                   8566123130126683
${page_id_17334}                101077151865360
${ma_hh_kv}                     mobile173391jdkl

*** Test Cases ***
Check thông báo hiển thị ở app
    [Tags]    KOL-17540   smoke    system    mobile-api    pro    dev
