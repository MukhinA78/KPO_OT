package KPOEDPM::LLRequestHandlers::SQ

public Object getSQRegisterData inherits KPOEDPM::LLRequestHandlers::LLRequestHandler

	override	List	fPrototype = \
									{\
										{ "AreaCode", StringType, "Area Code", TRUE, undefined }, \
										{ "DateFrom", StringType, "Date from", TRUE, undefined }, \
										{ "DateTo", StringType, "Date to", TRUE, undefined } \
									}
	
	override function Dynamic Execute(
		Dynamic		ctxIn,
		Dynamic		ctxOut,
		Record		request )
		
		Object		prgCtx = .PrgSession()
		Assoc 		ret
		String 		sqlStr, addWhere = ' where 1=1 '
		Dynamic 	status
		Dynamic		iniSQSettings	=	CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpoedpm', 'SQClassifications' )
		Integer		mainFolderID = iniSQSettings.mainfolderID
		
		ret.ok = true
		
		if isFeature( request, "AreaCode" ) && isDefined( request.AreaCode ) && ( request.AreaCode != '' )
			addWhere += Str.Format( " and sqtab.AreaCode = %1 " , Str.SQLString( request.AreaCode ) )
		end
		
		if isFeature( request, "DateFrom" ) && isDefined( request.DateFrom )
			addWhere += Str.Format( " and sqtab.DateReceivedbyEngineering >= %1 ", Str.SQLString( request.DateFrom ) )
		end
		
		if isFeature( request, "DateTo" ) && isDefined( request.DateTo )
			addWhere += Str.Format( " and sqtab.DateReceivedbyEngineering <= %1 ", Str.SQLString( request.DateTo ) )
		end
		
		sqlStr = "select sqtab.* " + \
				" , case when sqtab.DateReceivedbyEngineering is not null and sqtab.Priority is not null then CONVERT(nvarchar,DATEADD(day, CAST(sqtab.Priority AS int),sqtab.DateReceivedbyEngineering),103) " + \
				" else null end as SQAnswerPlannedCompletionDate " + \
				" from " + \
				" (select Rev.DataID as RevDataID " + \
				" ,(select CatN1.ValStr from LLAttrData CatN1 where CatN1.ID = CatN.ID and CatN1.DefID = CatN.DefID and CatN1.VerNum = CatN.VerNum " + \
				" and CatN1.AttrID = 29) as CompleteNumber " + \
				" ,(select Cat8.ValStr from LLAttrData Cat8 where Cat8.ID = CatN.ID and Cat8.DefID = CatN.DefID and Cat8.VerNum = CatN.VerNum " + \
				" and Cat8.AttrID = 24) as Revision " + \
				" ,(select D.Attr_Code from KPO_Docs_AreaCodes D where D.Attr_RecordID = (Select Cat7.ValInt from LLAttrData Cat7 where Cat7.DefID = CatN.DefID " + \
				" and Cat7.ID = CatN.ID and Cat7.VerNum = CatN.VerNum and Cat7.AttrID = 3)) as AreaCode " + \
				" ,(select Cat1.ValStr from LLAttrData Cat1 where Cat1.ID = CatH.ID and Cat1.DefID = CatH.DefID and Cat1.VerNum = CatH.VerNum " + \
				" and Cat1.AttrID = 2) as OriginatorName " + \
				" ,(select Cat2.ValStr from LLAttrData Cat2 where Cat2.ID = CatH.ID and Cat2.DefID = CatH.DefID and Cat2.VerNum = CatH.VerNum " + \
				" and Cat2.AttrID = 3) as ContractorCompanyKPODept " + \
				" ,(select Cat3.ValDate from LLAttrData Cat3 where Cat3.ID = CatH.ID and Cat3.DefID = CatH.DefID and Cat3.VerNum = CatH.VerNum " + \
				" and Cat3.AttrID = 6) as DateReceivedbyEngineering " + \
				" ,(select Cat4.ValStr from LLAttrData Cat4 where Cat4.ID = CatH.ID and Cat4.DefID = CatH.DefID and Cat4.VerNum = CatH.VerNum " + \
				" and Cat4.AttrID = 7) as Priority " + \
				" ,(select Cat5.ValLong from LLAttrData Cat5 where Cat5.ID = CatH.ID and Cat5.DefID = CatH.DefID and Cat5.VerNum = CatH.VerNum " + \
				" and Cat5.AttrID = 8) as Title " + \
				" ,(select Cat6.ValStr from LLAttrData Cat6 where Cat6.ID = CatH.ID and Cat6.DefID = CatH.DefID and Cat6.VerNum = CatH.VerNum " + \
				" and Cat6.AttrID = 9) as KeyWords " + \
				" ,(select Cat9.ValStr from LLAttrData Cat9 where Cat9.ID = CatH.ID and Cat9.DefID = CatH.DefID and Cat9.VerNum = CatH.VerNum " + \
				" and Cat9.AttrID = 10) as Discipline " + \
				" ,(select Cat10.ValStr from LLAttrData Cat10 where Cat10.ID = CatH.ID and Cat10.DefID = CatH.DefID and Cat10.VerNum = CatH.VerNum " + \
				" and Cat10.AttrID = 11) as Category " + \
				" ,(select Cat11.ValStr from LLAttrData Cat11 where Cat11.ID = CatH.ID and Cat11.DefID = CatH.DefID and Cat11.VerNum = CatH.VerNum " + \
				" and Cat11.AttrID = 12) as ResponseBy " + \
				" ,(select STRING_AGG(CONVERT(nvarchar,Cat12.ValDate,103), '; ') " + \
				" from LLAttrData Cat12 where Cat12.ID = CatH.ID and Cat12.DefID = CatH.DefID and Cat12.VerNum = CatH.VerNum " + \
				" and Cat12.AttrID = 13) as SentToDesignCompany " + \
				" ,(select STRING_AGG(CONVERT(nvarchar,Cat13.ValDate,103), '; ') " + \
				" from LLAttrData Cat13 where Cat13.ID = CatH.ID and Cat13.DefID = CatH.DefID and Cat13.VerNum = CatH.VerNum " + \
				" and Cat13.AttrID = 14) as ReceivedFromDesignCompany " + \
				" ,(select Cat14.ValStr from LLAttrData Cat14 where Cat14.ID = CatH.ID and Cat14.DefID = CatH.DefID and Cat14.VerNum = CatH.VerNum " + \
				" and Cat14.AttrID = 15) as ApprovedBy " + \
				" ,(select Cat15.ValStr from LLAttrData Cat15 where Cat15.ID = CatH.ID and Cat15.DefID = CatH.DefID and Cat15.VerNum = CatH.VerNum " + \
				" and Cat15.AttrID = 19) as Status " + \
				" ,(select STRING_AGG(CONVERT(nvarchar,Cat16.ValDate,103), '; ') " + \
				" from LLAttrData Cat16 where Cat16.ID = CatH.ID and Cat16.DefID = CatH.DefID and Cat16.VerNum = CatH.VerNum " + \
				" and Cat16.AttrID = 16) as EngineeringResponseDate " + \
				" ,(select Cat17.ValStr from LLAttrData Cat17 where Cat17.ID = CatH.ID and Cat17.DefID = CatH.DefID and Cat17.VerNum = CatH.VerNum " + \
				" and Cat17.AttrID = 17) as RefWKPSOW " + \
				" ,(select Cat18.ValStr from LLAttrData Cat18 where Cat18.ID = CatH.ID and Cat18.DefID = CatH.DefID and Cat18.VerNum = CatH.VerNum " + \
				" and Cat18.AttrID = 18) as Comments " + \
				" ,MainComp.DataID as MainCompID, ChildComp.DataID as ChildCompID, DocSQ.DataID as DocSQID, DocSQA.DataID as DocSQAID, DocSQCO.DataID as DocSQCOID " + \
				" ,(select Cat9.ValInt from LLAttrData Cat9 where Cat9.ID = CatN.ID and Cat9.DefID = CatN.DefID and Cat9.VerNum = CatN.VerNum and Cat9.AttrID = 18) as 'Historical' " + \
				" ,MasSQ.DataID as MasSQID, MasSQ.Name as MasSQName, MasSQA.DataID as MasSQAID, MasSQA.Name as MasSQAName, MasSQCO.DataID as MasSQCOID, MasSQCO.Name as MasSQCOName " + \
				" from DTreeCore Rev " + \
				" inner join DTreeCore MainComp on MainComp.DataID = -Rev.ParentID " + \
				" inner join DTreeCore ChildComp on ChildComp.ParentID = Rev.DataID " + \
				" left join DTreeCore DocSQ on DocSQ.ParentID = ChildComp.DataID and DocSQ.Deleted = 0 and DocSQ.SubType = 136 " + \
				" and (select count(CDSQ.ID) from LLClassify CDSQ where CDSQ.ID=DocSQ.DataID " + \
				" and CDSQ.CID = (select DTSQC.DataID from DTreeCore DTSQC where DTSQC.Name = 'Site Query' and DTSQC.Deleted = 0 and DTSQC.SubType = 199) ) > 0 " + \
				" left join DTreeCore DocSQA on DocSQA.ParentID = ChildComp.DataID and DocSQA.Deleted = 0 and DocSQA.SubType = 136 " + \
				" and (select count(CDSQA.ID) from LLClassify CDSQA where CDSQA.ID=DocSQA.DataID " + \
				" and CDSQA.CID = (select DTSQAC.DataID from DTreeCore DTSQAC where DTSQAC.Name = 'SQ Answer' and DTSQAC.Deleted = 0 and DTSQAC.SubType = 199) ) > 0 " + \
				" left join DTreeCore DocSQCO on DocSQCO.ParentID = ChildComp.DataID and DocSQCO.Deleted = 0 and DocSQCO.SubType = 136 " + \
				" and (select count(CDSQCO.ID) from LLClassify CDSQCO where CDSQCO.ID=DocSQCO.DataID " + \
				" and CDSQCO.CID = (select DTSQCOC.DataID from DTreeCore DTSQCOC where DTSQCOC.Name = 'SQ Close Out' and DTSQCOC.Deleted = 0 and DTSQCOC.SubType = 199) ) > 0 " + \
				" left join LLAttrData CatH on CatH.ID = ChildComp.DataID and CatH.KeyID = 1 and CatH.ValStr = 'SQ_Historical' " + \
				" and  CatH.VerNum = (select max(CatHV.VerNum) from LLAttrData CatHV where CatHV.ID = CatH.ID and CatHV.DefID = CatH.DefID and  CatHV.KeyID = 1) " + \
				" left join LLAttrData CatN on CatN.ID = ChildComp.DataID and CatN.KeyID = 1 and CatN.ValStr = 'SQ Number' " + \
				" and  CatN.VerNum = (select max(CatNV.VerNum) from LLAttrData CatNV where CatNV.ID = CatN.ID and CatNV.DefID = CatN.DefID and  CatNV.KeyID = 1) " + \
				" left join DTreeCore MasSQ on MasSQ.ParentID = DocSQ.DataID and MasSQ.SubType = 144 and MasSQ.Deleted = 0 and MasSQ.Ordering = 0 " + \
				" left join DTreeCore MasSQA on MasSQA.ParentID = DocSQA.DataID and MasSQA.SubType = 144 and MasSQA.Deleted = 0 and MasSQA.Ordering = 0 " + \
				" left join DTreeCore MasSQCO on MasSQCO.ParentID = DocSQCO.DataID and MasSQCO.SubType = 144 and MasSQCO.Deleted = 0 and MasSQCO.Ordering = 0 " + \
				" where Rev.Deleted = 0 and MainComp.Deleted = 0 and ChildComp.Deleted = 0 " + \
				" and Rev.SubType = 138 and MainComp.SubType = 136 and MainComp.ParentID = %1) sqtab " + \
				" %2 " + \
				" order by sqtab.CompleteNumber "
		
		sqlStr = Str.Format( sqlStr, Str.SQLString( mainFolderID ), addWhere )
		
		status = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr)
		if IsError(status)
			ret.ok = false
			ret.errMsg = 'SQL Error: ' + Error.ErrorToString( status ) 
		else
			ret.data = status
		end

		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )

	end

end
