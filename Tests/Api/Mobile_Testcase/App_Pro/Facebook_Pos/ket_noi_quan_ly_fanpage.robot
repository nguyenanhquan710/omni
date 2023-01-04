*** Settings ***
Resource            ket_noi_quan_ly_fanpage_kw.robot

Suite Setup          Set bearer token cho testcase mobile

*** Variables ***
${page_id_1}              102336728901336
${page_name}            U là trời.
@{fanpage_id_list}           102336728901336            205023670352648     103499714808323         171891621602866     111037168466134
@{fanpage_name_list}         U là trời.                 Tracy 90            Thời trang công sở      Page zozobin        Page này dùng để test thôi nhé
@{access_token_list}     EAAGINEDhQzIBACmTDK0kj0A5rHDCgEITxZBctk5s9cZBtGuSBuwkzpMrZCggj3i9ZBcLoZAqC3EpzAasNPXzuhZANZCQGzFCEqbMVPOZAD2m9bpffRnvDp8oaASuHsGd7tsKItvQMFVLwkeViHshpLwkU2AT9ZAeakY4HU0IjR3KZBp2rYcrUdpkZCZA
        ...       EAAGINEDhQzIBAFts3SGctEjrS3OsBXGeKmqK07znIDqC1s5UZCsbvZAHZCW3JVybE677nVnj88SPImt82ZCAoP3pSAmZASF2Y1JFT1tq2w97ZC5OoqClfnuUdrcnCHAyKH9ExsE44ndz6sReQqNFEQz4XQu4awdnasUgjE9dZAn1EZBIt01YtYKi
        ...       EAAGINEDhQzIBADfpyz3ZBOhLLzcejZCGRSw68KXnkSx4S7ZBYpGJHurZCkRTzQCYA9MdMdZB78eS3pj5ZCaOUWoxaOZCX3SvZCrcaKyVZC0cu6fi1jgffPAVQKZBvUUiiWgQWSbF4ZCkitp0pIs0tDqZAMjohlIZC4QSGl3ZBZCZAVZBjI12aiiRbN9GZAy1dr
        ...       EAAGINEDhQzIBAPb7oZBhPkFaUkJKrbythrsj3Sr0UOZCOukcWDFEwZC82sP0wtDjcktJg7ZCDHMrz93ewF6iV3xQJ0idXCulEtEzlfRtQY12e2OcGa3ZAMUUZAuun4A2MiNW5iRFTThsdzV40reFmGPR32ReLZCM9btq8pMawx7bGfPZANInlz1y
        ...       EAAGINEDhQzIBACZB7njEWUA2bkc86XZBwR13pIC36BV2WFJ1lfHZCIgGTNJnTm5O9wnZCuUAIE5vtsq5iUkx7IjhZCrBxYZBdolXQ3BXCYQiOgNTeuyY42sbvl8VkOFeNi6rOTapvN6sCPuJzLmzl4rpCJxZCG2lKcd6kl1SRMdjuXc1FkSkjfd
*** Test Cases ***
Kết nối từ màn hội thoại - Gian chưa có kết nối nào và kết nối 1 page từ màn hội thoại
    [Tags]     KOL-16228    smoke    mobile-api    pro    dev
    [Setup]     run keyword and ignore error        Xóa Kết Nối Facebook Fanpage Bằng Fanpage Id        ${page_id_1}
    Thêm kết nối shop theo fanpage id               ${page_id_1}    ${page_name}
    Kiểm tra thông tin kết nối tại Connect Facebook Fanpage                      "name":"${page_name}"
    Lấy thông tin Fanpage đã kết nối tại màn hình hội thoại      ${page_id_1}

Kết nối từ màn Thêm kết nối - Kết nối quá số lượng Blockunit cho phép
    [Documentation]     1 block unit sẽ cho kết nối tối đa 5 fanpage
    [Tags]        KOL-16233    smoke    mobile-api    pro    dev
    Xóa Tất Cả Các Kết Nối Facebook Fanpage
    run keyword and ignore error    Thay đổi tính năng Block Unit trong quản lý fanpage     1
    Thêm nhiều kết nối Fanpage Facebook     ${fanpage_id_list}     ${fanpage_name_list}    ${access_token_list}
    Kiểm tra thông tin kết nối tại Connect Facebook Fanpage                      "name":"${fanpage_name_list}[0]"    "name":"${fanpage_name_list}[1]"
    ...     "name":"${fanpage_name_list}[2]"    "name":"${fanpage_name_list}[3]"    "name":"${fanpage_name_list}[4]"



