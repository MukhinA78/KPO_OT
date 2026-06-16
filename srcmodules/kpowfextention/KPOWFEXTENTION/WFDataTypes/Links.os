package KPOWFEXTENTION::WFDataTypes

public object Links inherits WFMAIN::WFObjectTypes::WFDataTypes

	override	String	fDataName = 'Links'
	override	Integer	fSubType = 1
	override	Integer	fType = 20


	
	override function List CheckTaskDone( \
			Object		prgCtx, \
			Dynamic		data )
			
			
			
			return( { True, '' } )
		end

	
	override function Assoc CreateNewInstance( \
			Object		prgCtx, \
			Dynamic		map = Undefined, \
			Dynamic		info = Undefined )
		
			Assoc		retVal
			
			
			
			retVal.OK = True
			retVal.Data = {}
			
			return( retVal )
		end

	
	override function Assoc CreateWorkData( \
			Object		prgCtx, \
			WAPIWORK	work, \
			List		wfInfo, \	// { workflow name, workflow id }
			Record		data )
			
			Assoc		retVal
			
			Object		session = prgCtx.WSession()
			
			
			retVal.OK = True
			
			if ( session.StartTrans() )
				retVal =  $WFMain.WAPIPkg.AddWorkDataPackage( \
															work, \
															.fType, \
															.fSubType, \
															data.USERDATA, \
															data.Description )
				
				if ( !session.EndTrans( retVal.OK ) )
					retVal.OK = False
					retVal.ErrMsg = [WFMain_ErrMsg.ErrorEndingTransaction]
				end
			else
				retVal.OK = False
				retVal.ErrMsg = [WFMain_ErrMsg.ErrorStartingTransaction]
			end
			
			return( retVal )
			
		end

	
	override function Assoc DeleteWorkData( \
			Object		prgCtx, \
			Dynamic		data )
			
			Assoc		retVal
			
			
			
			retVal.OK = True
			
			return( retVal )
		end

	
	override function Dynamic LoadStartTaskWorkData( \
			Object		prgCtx, \
			Record		taskInfo, \
			Dynamic		data, \
			Integer		holderID )
			
			Dynamic		retVal = data
			
			
			
			return( retVal )
		end

	
	override function Dynamic LoadTaskWorkData( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Record		taskInfo, \
			Dynamic		data )
			
			Dynamic		retVal = data
			
			
			
			return( retVal )
		end

	
	override function Dynamic LoadWorkData( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Dynamic		data )
			
			Dynamic		retVal = data
			
			
			
			return( retVal )
		end

	
	override function Dynamic ReadyForModification( \
			Object		prgCtx, \
			Dynamic		data, \
			String		name = '' )
			
			
			Dynamic		retVal = data
			Assoc		newWFLinks = Assoc.CreateAssoc()
			
			
			if ( Type( data ) == StringType )
				retVal = Str.StringToValue( data )
			end
			
			if ( Type( retVal ) == ListType || Type( retVal ) == Assoc.AssocType )
			
				if ( Type( retVal ) == Assoc.AssocType )
					
					if ( Assoc.IsKey( retVal, "WFLinks" ) )
						
						retVal = retVal.WFLinks
						
					
					elseif ( Length( Assoc.Keys( retVal ) ) == 0 )
						
						newWFLinks.LinkActive	= FALSE
						newWFLinks.LinkName		= ''
						newWFLinks.LinkURL		= ''
						newWFLinks.LinkLockBtn	= FALSE
						newWFLinks.LinkInviseBtn= FALSE
										
						retVal = newWFLinks
					end
				else
					
					newWFLinks.LinkActive	= FALSE
					newWFLinks.LinkName		= ''
					newWFLinks.LinkURL		= ''
					newWFLinks.LinkLockBtn	= FALSE
					newWFLinks.LinkInviseBtn= FALSE
										
					retVal = newWFLinks
				end
				
			end
			
			return retVal
			
		end

	
	override function Assoc RemoveWorkData( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Dynamic		data )
			
			Assoc		retVal
			
			
			
			retVal.OK = True
			
			return( retVal )
		end

	
	override function Assoc SaveWorkData( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Record		taskRec, \
			Dynamic		data )
			
			Assoc		retVal
			
			
			
			retVal.OK = True
			
			return( retVal )
		end

	
	override function Dynamic SetReviewData( \
			Object		prgCtx, \
			Dynamic		data )
			
			Dynamic		retVal = data
			
			
			
			return( retVal )
		end

	
	override function Assoc SetSubWorkData( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnID, \
			Integer		returnTaskID, \
			Dynamic		fromData, \
			Dynamic		toData, \
			Dynamic		data )
			
			Assoc		retVal
			
			
			
			retVal.OK = True
			
			return( retVal )
		end

	
	override function Assoc SetSubWorkReturnData( \
			Object		prgCtx, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnID, \
			Integer		returnTaskID, \
			Dynamic		fromData, \
			Dynamic		toData, \
			Dynamic		data )
			
			Assoc		retVal
			
			
			
			retVal.OK = True
			
			return( retVal )
		end

end
