sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_1\01_Create_KPO_Marketing_ECP_Period.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_1\02_Create_KPO_Marketing_ECP_Sender.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_1\03_Create_KPO_Marketing_ECP_Receiver.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_1\04_FILL_PMEDocs_DictionariesList.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_1\05_FILL_PMEDocs_DictNames.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_1\06_FILL_PMEDocs_DictionariesAttrs.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_1\07_FILL_PMEDocs_AttrNames.sql

sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_2\01_Create_KPO_Marketing_AOA_ContractNumber.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_2\02_Create_KPO_Marketing_AOA_Contractor.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_2\03_Create_KPO_Marketing_AOA_PowerOfAttorney.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_2\04_Create_KPO_Marketing_ActsPeriod.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_2\11_Fill_KPO_Marketing_AOA_ContractNumber.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_2\12_Fill_KPO_Marketing_AOA_Contractor.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_2\13_Fill_KPO_Marketing_AOA_PowerOfAttorney.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_2\14_Fill_KPO_Marketing_ActsPeriod.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_2\20_FILL_Dictionaries_List.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_2\21_FILL_Dictionaries_Names.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_2\22_FILL_DictAttributes.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_2\23_FILL_AttrNames.sql

sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_3\01_Create_KPO_Marketing_CS_Company.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_3\02_Create_KPO_Marketing_SI_Company.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_3\03_Create_KPO_Marketing_MFP_Copy.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_3\04_Create_KPO_Marketing_SI_Direction.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_3\11_Fill_KPO_Marketing_CS_Company.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_3\12_Fill_KPO_Marketing_SI_Company.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_3\13_Fill_KPO_Marketing_MFP_Copy.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_3\20_FILL_Dictionaries_List.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_3\21_FILL_Dictionaries_Names.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_3\22_FILL_DictAttributes.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_3\23_FILL_AttrNames.sql

sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_4\01_Create_KPO_Marketing_ECP_Copy.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_4\11_Fill_KPO_Marketing_ECP_Copy.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_4\20_FILL_Dictionaries_List.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_4\21_FILL_Dictionaries_Names.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_4\22_FILL_DictAttributes.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_4\23_FILL_AttrNames.sql

sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_5\01_Create_KPO_Marketing_MFP_CompanyCPC.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_5\02_Create_KPO_Marketing_MFP_CompanySub.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_5\03_Create_KPO_Marketing_MFP_Sender.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_5\04_Create_KPO_Marketing_MFP_Receiver.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_5\11_Fill_KPO_Marketing_MFP_CompanyCPC.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_5\12_Fill_KPO_Marketing_MFP_CompanySub.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_5\13_Fill_KPO_Marketing_MFP_Sender.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_5\14_Fill_KPO_Marketing_MFP_Receiver
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_5\20_FILL_Dictionaries_List.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_5\21_FILL_Dictionaries_Names.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_5\22_FILL_DictAttributes.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_5\23_FILL_AttrNames.sql

sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_6\01_Create_KPO_Marketing_Quarter.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_6\11_Fill_KPO_Marketing_Quarter.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_6\20_FILL_Dictionaries_List.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_6\21_FILL_Dictionaries_Names.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_6\22_FILL_DictAttributes.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_6\23_FILL_AttrNames.sql

sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_7\01_Create_KPO_Marketing_AOA_Decade.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_7\11_Fill_KPO_Marketing_AOA_Decade.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_7\20_FILL_Dictionaries_List.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_7\21_FILL_Dictionaries_Names.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_7\22_FILL_DictAttributes.sql
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i dictionaries_7\23_FILL_AttrNames.sql


sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i notification_templates\01_ADD_NOTIFICATION_TEMPLATES.SQL
sqlcmd -S kpcdbs14\xecm,1438 -d cstst214 -U otadmin21 -P Qwerty123 -i create_docx_ref_type\create_types.SQL
pause
