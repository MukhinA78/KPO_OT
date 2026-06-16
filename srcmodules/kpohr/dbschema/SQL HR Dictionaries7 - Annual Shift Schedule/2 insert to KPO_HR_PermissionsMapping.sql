insert into KPO_HR_PermissionsMapping (ClassificationId, DocumentTypeId, GroupOrRole, Permission)
values(
(select d.DataID from DTree d where d.Name = 'National' and d.SubType = 199), 
(select t.Attr_RecordID from KPO_HR_E_DocumentTypes t where t.Attr_Type = 'Annual Shift Schedule'),
(select k.ID from KUAF k where k.Name = 'HR : SAP Integration' and k.[Type] = 1), 258191);

insert into KPO_HR_PermissionsMapping (ClassificationId, DocumentTypeId, GroupOrRole, Permission)
values(
(select d.DataID from DTree d where d.Name = 'National' and d.SubType = 199), 
(select t.Attr_RecordID from KPO_HR_E_DocumentTypes t where t.Attr_Type = 'Annual Shift Schedule'),
(select k.ID from KUAF k where k.Name = 'HR : Payroll' and k.[Type] = 1), 258191);

insert into KPO_HR_PermissionsMapping (ClassificationId, DocumentTypeId, GroupOrRole, Permission)
values(
(select d.DataID from DTree d where d.Name = 'National' and d.SubType = 199), 
(select t.Attr_RecordID from KPO_HR_E_DocumentTypes t where t.Attr_Type = 'Annual Shift Schedule'),
(select k.ID from KUAF k where k.Name = 'HR : Management' and k.[Type] = 1), 36867);

insert into KPO_HR_PermissionsMapping (ClassificationId, DocumentTypeId, GroupOrRole, Permission)
values(
(select d.DataID from DTree d where d.Name = 'National' and d.SubType = 199), 
(select t.Attr_RecordID from KPO_HR_E_DocumentTypes t where t.Attr_Type = 'Annual Shift Schedule'),
N'@User', 36867);

insert into KPO_HR_PermissionsMapping (ClassificationId, DocumentTypeId, GroupOrRole, Permission)
values(
(select d.DataID from DTree d where d.Name = 'National' and d.SubType = 199), 
(select t.Attr_RecordID from KPO_HR_E_DocumentTypes t where t.Attr_Type = 'Annual Shift Schedule'),
N'@LineManager', 36867);