*** Variables ***
${texbox_search_sx_mathang}    //input[@id='productSearchInput']
${button_hoanthanh}    //div[contains(@class, 'k-window-poup') and contains(concat(' ',normalize-space(@style),' '),' display: block; ')]//div[contains(@class, 'kv-window-footer')]//a[contains(text(), 'Hoàn thành')]
${item_hang_sx_in_dropdownlist}     //li[@ng-repeat="suggestion in suggestions track by $index"]//p
${textbox_ma_phieu_sx}      //input[@placeholder='Mã phiếu tự động']
