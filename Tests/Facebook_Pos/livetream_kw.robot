*** Settings ***
Resource     ../../Api/Facebook/livesteam.robot
*** Settings ***
Resource           ../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../Web/KiotViet/dang_nhap.robot
Resource           ../../Web/Pos_Online/Ban_hang_online/sale_online.robot
Library            DateTime
*** Variables ***
*** Keywords ***