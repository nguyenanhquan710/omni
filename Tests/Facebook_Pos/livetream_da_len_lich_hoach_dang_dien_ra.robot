*** Settings ***
Resource     ../../Api/Facebook/livesteam.robot
Resource     ../../Tests/Facebook_Pos/livetream_kw.robot
*** Variables ***
${email_fb}         an.nt1@citigo.com.vn
${pass_fb}          kiotonline@987654321
${page_fb_1}        Page này dùng để spam những kẻ đáng ghét ahihi
${page_fb_2}        U là trời.
*** Test Cases ***
Check trường hợp không có bài đang phát trực tiếp trên page
    [Tags]     KOL-4       system      livestream
    Đăng nhập quản lý trên Kiotviet             ${web_url}    ${account}    ${password}
    Đăng nhập Facebook Pos                      ${email_fb}   ${pass_fb}
    sale_online.Chuyển đổi page                             ${page_fb_1}