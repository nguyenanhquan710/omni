*** Settings ***
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        ../../../Common/Lib/common_web_keywords.robot
Resource        ../../../Resources/Environment_Data/Env_Product/${env}.robot
*** Keywords ***
Đi đến trang 'hoá đơn'
    go to   ${url_hoa_don}
    wait until page finish loading

*** Variables ***
${url_hoa_don}                ${URL}/#/Invoices
${xpath_hoa_don_cuoi_cung}    //*[@id="grdInvoices"]/div[2]/table/tbody/tr[2]
${table_hoa_don}    (//tbody[@role="rowgroup"])[2]
${table_responsive}    //div[@class="table-responsive"][1]