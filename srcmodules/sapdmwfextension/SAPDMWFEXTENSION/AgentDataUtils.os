package SAPDMWFEXTENSION

public object AgentDataUtils inherits SAPDMWFEXTENSION::SapdmwfextensionRoot

	public function Assoc Create()
		Assoc agentData = Assoc.CreateAssoc()
		
		agentData.Handler = ''
		agentData.Method = ''
		agentData.SendOn = ''
		agentData.Params = ''
		
		return agentData
	end
	

	public function void FromRecArray( Record	r, Assoc agentData )
		if ( RecArray.IsColumn( r, 'Handler' ) )
			agentData.Handler = $LLIAPI.FormatPkg.ValToString( r.Handler )
		end	
		
		if ( RecArray.IsColumn( r, 'Method' ) )
			agentData.Method = $LLIAPI.FormatPkg.ValToString( r.Method )
		end
		
		if ( RecArray.IsColumn( r, 'SendOn' ) )
			agentData.SendOn = $LLIAPI.FormatPkg.ValToString( r.SendOn )
		end
	
		if ( RecArray.IsColumn( r, 'Params' ) )
			agentData.Params = $LLIAPI.FormatPkg.ValToString( r.Params )
		end
	end

	public function String GetXML(Assoc agentData)
		String result
	                
		Object obj = $XML.XmlUtil.GetWriter(Undefined)
		if (IsDefined(obj) && IsNotError(obj) && IsDefined(obj.Writer) && IsNotError(obj.Writer))
		   Object writer = obj.Writer
	
		   Assoc emptyAttrs = Assoc.CreateAssoc() 
		   writer.StartElement("rows", emptyAttrs) 
	
		   writer.fIndentLevel = writer.fIndentLevel + 1
		   writer.SetIndentSpace(writer.fIndentSpace) 
		   
		   writer.WriteElement("handler", agentData.Handler, emptyAttrs) 
		   writer.WriteElement("method", agentData.Method, emptyAttrs)
		   writer.WriteElement("sendon", agentData.SendOn, emptyAttrs)	   
		   writer.WriteElement("params", agentData.Params, emptyAttrs)	   	   
	
		   writer.EndElement() // root-node 
		   result = writer.GetBuffer() 
		end
		
		return result
	
	end

end
