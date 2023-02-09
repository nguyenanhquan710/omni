*** Settings ***
Resource                        ../../../../../Tests/Api/Pos_Online/Lazada/tao_don_dat_hang_kw.robot

Suite Setup        Get BearerToken as suite variable    admin
*** Test Cases ***
[Lazada] Danh sách hội thoại hiển thị