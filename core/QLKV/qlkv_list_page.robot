*** Variables ***
${textbox_qlkv_username}    //input[@id='UserName']
${textbox_qlkv_password}    //input[@id='Password']
${button_qlkv_login}    //input[@name='quan-ly']
${menu_qlkv_list_retailer}    //a[contains(text(),'List Retailers')]
${button_add_retailer}    //a[contains(text(),' Add retailer')]
${textbox_qlkv_details_name}    //article[1]//span[contains(text(),'Name')]/..//input
${textbox_qlkv_address}   //span[contains(text(),'Address')]/..//input
${textbox_qlkv_khuvuc}    //input[@id='locationSearchInput']
${textbox_qlkv_phuongxa}    //input[@id='wardSearchInput']
${textbox_qlkv_domain}    //span[contains(text(),'Domain')]/..//input
${textbox_qlkv_phone}    //span[contains(text(),'Phone')]/..//input
${textbox_qlkv_website}   //span[contains(text(),'Website')]/..//input
${combobox_contract_type}   //label//span[contains(text(),'Contract Type:')]/..//span[contains(text(),'select')]
${contract_type}    //li[contains(@class,'k-item')][contains(text(),'{0}')]
${textbox_maximum_branch}    //span[contains(text(),'Maximum Branchs')]/..//input
${textbox_maximum_product}    //span[contains(text(),'Maximum Products')]/..//input
${textbox_maximum_fanpage}    //span[contains(text(),'Maximum Fanpages')]/..//input
${textbox_purchase_kiotmail}    //span[contains(text(),'Purchase KiotMail')]/..//input
${combobox_industry}    //label//span[contains(text(),'Industry')]/..//span[contains(text(),'select')]
${item_industry_indropdown}     //li[contains(text(),'{0}')]
${industry_type}    //li[contains(@class,'k-item')][contains(text(),'{0}')]
${textbox_startdate}   //span[contains(text(),'Start date')]/..//input
${textbox_enddate}   //span[contains(text(),'Expires on')]/..//input
${checkbox_sample_data}   //aside[contains(@class,'frRadioCheck')]//a
${textbox_qlkv_firstbranch_name}    //article[2]//span[contains(text(),'Name')]/..//input
${textbox_qlkv_admin_name}    //article[3]//span[contains(text(),'Name')]/..//input
${textbox_admin_username}   //span[contains(text(),'Username')]/..//input
${textbox_admin_password}   //span[contains(text(),'Password')]/..//input
${button_creat}   //button[contains(text(),' Create ')]
#
${textbox_keyword}      //input[@placeholder='Keyword']
