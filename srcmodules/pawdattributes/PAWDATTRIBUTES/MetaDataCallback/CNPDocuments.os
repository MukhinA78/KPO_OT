package PAWDATTRIBUTES::MetaDataCallback

// Для документов внури "Procurement CNP Profile" добавляет регион-признак привязки документа к Distribution Form
public object CNPDocuments inherits INDEXLIBRARY::MetaDataCallback
	
	override Boolean fEnabled = true
	
	override function Assoc Registration()
		
		Assoc	a
		a.include = TRUE
		a.applTypes = {}
		a.nodetypes = {$ApplTypeDocument}
		
		if isDefined( $ELSEARCH )
			a = .ExcludeELTypes( a )
		end
		
		return a
	end
	
	override function Assoc Execute( Object prgCtx, DAPINODE node, DAPIVERSION version = Undefined, Assoc dataPkg = Undefined )
		
		Assoc retVal
		retVal.ok = true
		
		Assoc isNodeInProcurementCNP =  $PAWDATTRIBUTES.Utils.IsNodeInProcurementCNP( prgCtx, node)
		
		if(isNodeInProcurementCNP.ok == true)
			
			Dynamic procurementSettings = $PAWDATTRIBUTES.Utils.getProcurementContractsProfileCatSettings( prgCtx )
			
			if ( IsDefined( procurementSettings ) && !IsError( procurementSettings ) )
				
				DAPINODE dfNode = $PAWDATTRIBUTES.Utils.GetDFInProcurementCNP( prgCtx, isNodeInProcurementCNP.OwnerNodeId, procurementSettings )
				
				if(IsDefined(dfNode))
					Assoc attrData = $LLIAPI.AttrUtil.GetAttrData(prgCtx, dfNode.pID, dfNode.pVERSIONNUM, false)
					
					Integer docAttrId = ( Type( procurementSettings.AttributeDocuments ) == IntegerType )?
								procurementSettings.AttributeDocuments : Str.StringToValue( procurementSettings.AttributeDocuments )
					
					Integer	docCatId = ( Type( procurementSettings.CategoryProcurementContractsProfile ) == IntegerType ) ?
								procurementSettings.CategoryProcurementContractsProfile : Str.StringToValue( procurementSettings.CategoryProcurementContractsProfile )
								
					List docIds =  $SSCOMMON.Utils.GetAttributeValueFromCategory(attrData.attrData, docCatId, docAttrId)
					
					Boolean isDFRelated = false
					if(IsDefined(docIds))
						Dynamic docId
						for docId in docIds
							if(docId == node.pID)
								isDFRelated = true
								break
							end
						end
					end
					
					$IndexObject.IndexObjectUtils.MetaString( "AKS_PRC_IsDFRelated", isDFRelated, dataPkg )
				end
				
			end
		end
		
		return retVal
	end
end