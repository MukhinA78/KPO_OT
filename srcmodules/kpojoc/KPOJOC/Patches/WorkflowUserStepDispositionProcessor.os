package KPOJOC::Patches

public object WorkflowUserStepDispositionProcessor inherits ELINK::eLinkObjects::EventProcessor::GenericEventProcessor::WorkflowEventProcessor::WorkflowStepReadyProcessor::WorkflowUserStepDispositionProcessor

	/*protected*/
	override function String _Subject(\
			Record	event,\
			Dynamic	obj,\
			Assoc	data )
		/* patced by KPOJOC *****
		 * we use custom subject from attribute "Subject prefix"
		 */
		String	subject
		
		//**** KPOJOC Patch start
		boolean		patchOk = false
		integer		workid, subworkid, taskid
		dynamic		subjectPrefixID, attrDef
		if( isFeature( obj, 'taskStatus' ) && isDefined( obj.taskStatus ) &&
			isDefined( obj.taskStatus.subwork_subworkid ) &&
			isDefined( obj.taskStatus.subworktask_taskid ) &&
			isDefined( obj.taskStatus.work_workid )
		)
			workid = obj.taskStatus.SubWorkTask_WorkID
			subworkid = obj.taskStatus.SubWorkTask_SubWorkID
			taskid = obj.taskStatus.SubWorkTask_TaskID
			string performerName = ( isFeature(obj, 'Performer') )?obj.Performer.Name:''
			object performerPrgCtx
			if( performerName )
				assoc resPrgCtx = LLIAPI::APIObjects::PrgSession.GetPrgCtx( performerName )
				if( resPrgCtx.ok )
					performerPrgCtx = resPrgCtx.pSession
					assoc packagesData = $KPOJOC.WFUtils.GetWorkPackages( performerPrgCtx, workid, subworkid, taskid )
					if( packagesData.ok ) 
						dynamic r, values, child
						boolean attrsPacckageIsFind = false
						integer i =1
						for ( i = 1; i<=Length( packagesData.data ); i+=1 )
							r = packagesData.data[ i ]
							Object dataType = $WFMain.WFPackageSubsystem.GetItem( { r.TYPE, r.SUBTYPE } )
							if ( IsDefined( dataType ) && dataType.OSName == 'WFAttributes' )
								attrsPacckageIsFind = true
								break
							end 
						end
						if( attrsPacckageIsFind )
							dynamic uData = r.USERDATA
							values = uData.Content.RootSet.ValueTemplate.Values[ 1 ]
							for child in uData.Content.RootSet.Children
								if ( child.Type == 600 && child.Name == "Subject_prefix" )
									subjectPrefixID = values.( child.ID ).Values[1]
									attrDef = child
									patchOk = true
									break
								end
							end
						end
					end
				end
			end
		end
		string subjectPrefix = ""
		if( patchOk )
			string pk = attrDef.CurrentPrimaryKey
			string tableName = attrDef.DictionaryTableName
			string sqlStr = str.format( "select [Attr_TemplatePrefix] from  [%1] where [%2] = %3", tableName, pk, subjectPrefixID )
			assoc dbRes = $SSCOMMON.Utils.execSQL( .fPrgCtx, this, sqlStr )
			if( dbRes.ok && length( dbRes.data ) > 0)
				subjectPrefix = dbRes.data[1].Attr_TemplatePrefix
			else
				patchOk = false
			end
		end
		
		if (patchOk && subjectPrefix)
			if ( IsDefined( obj.taskStatus.SubWork_Title ) )
				
				subject = Str.Format("%1: %2 - %3",
								subjectPrefix,
								obj.taskStatus.SubWork_Title, 
								obj.taskStatus.SubWorkTask_Title )
			
			else
				
				subject = Str.Format( "%1",  subjectPrefix)
				
			end
		//**** KPOJOC Patch end
		else
			//default	
			if ( IsDefined( obj.taskStatus.SubWork_Title ) )
				
				subject = Str.Format( 
					[ELINK_HTMLLABEL.ActionRequested12], 
								obj.taskStatus.SubWork_Title, 
								obj.taskStatus.SubWorkTask_Title )
				
			else
				
				subject = Str.Format( [ELINK_HTMLLABEL.ActionRequested] )
				
			end
		end
		return subject
		
	end
	
end
