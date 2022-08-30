*** Settings ***
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource    tao_hoa_don_hh_thuong_kw.robot

Suite Setup        run keywords     Login qua API
...                AND              Kiểm tra hàng hóa KV đã được tạo           ${list_ma_hang_tren_kv[0]}         ${list_ten_san_pham_tren_kv[0]}
...                AND              Kiểm tra hàng hóa KV đã được tạo           ${ma_sp_KV_lodate[0]}              ${ten_sp_tren_KV_lodate[0]}