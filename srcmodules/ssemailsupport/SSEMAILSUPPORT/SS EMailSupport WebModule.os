package SSEMAILSUPPORT

public object #'SS EMailSupport WebModule'# inherits WEBDSP::WebModule

	override	List	fDependencies = { { 'kernel', 16, 2 }, { 'elink', 16, 2 } }
	override	Boolean	fEnabled = TRUE
	override	String	fModuleName = 'ssemailsupport'
	override	String	fName = 'EMailSupport'
	override	List	fOSpaces = { 'ssemailsupport' }
	override	String	fSetUpQueryString = 'func=ssemailsupport.configure&module=ssemailsupport&nextUrl=%1'
	public		Boolean	fSettingsInheritFromLL = TRUE
	public		String	fSettingsPrefix = 'SS'
	override	List	fVersion = { '21', '4', 'r', '0' }


	override script #'0 SetDependencies'#
		
		//	This function is used by programmers in the builder to set .fDependencies
		//	(see .Documentation() for a description of .fDependencies).
		
		function void SetDependencies()
			
			.fDependencies = \
				{ \
					{ 'kernel', 10, 0 }, \
					{'elink',10,0} \
				}
		end
	
	endscript
	
	override script #'0 SetVersion'#
	
		// This script is used by programmers from the builder
		// to set the .fVersion feature.
		//
		Function void SetVersion()
		
			
			.fversion = {'21','4','r','0'}
		end
	endscript

	override script Documentation
	
		#ifdef	DOCUMENTATION
		
		
		
		Description:
		
		Data Members:
			List fFilesToCopy
				A List of pairs (sublists). The first element of each sublist
				is the 'before file install is complete' location of the files
				and the second element of each sublist is the 'where this file
				belongs after file install'. The various %'s mean the following:
				
					%1		File.Separator()
					%2		$Kernel.ModuleUtils.FindModulePath()
					%3		$Kernel.ModuleUtils.FindModulePath( 'yourModuleNameHere' )
					%4		WebSupport Folder
					%5		this module's name
					%6		Documentation Folder for a module( only used when builder exists )
		
			String fHTMLPrefix
				The result of .HTMLPrefix() is cached here. Only use the
				method for accessing this value.
		
			Boolean fIsSystemModule
				In a web module this feature carries the additional
				meaning that if false, html templates and such will be found
				under the "module" folder. (true indicates that this module is 
				a basic part of livelink developed by OpenText that cannot be 
				removed.)
			
			String fSetupQueryString
				The query to send to livelink to perform module
				configuration and DB installation. (Typically this will point at
				the Configure request handler orphaned from webadmin.)
			
			String fSupportPrefix
				The result of .SupportPrefix() is cached here. Only use the
				method for accessing this value.
				
			String fDocTitle
				Title of the module developer's documentation. It will be
				inserted into OTHOME/builder/documentation/index.html when user installs
				the module. If no fDocTitle is defined but module documentation presents,
				the module name will be used as documentation title.
							
			String fDocDescription
				Description of the module developer's documentation. It will be
				inserted into OTHOME/builder/documentation/index.html after documentation
				title when user installs the module. If module developer wants to put a 
				hyperlink in description, he/she should do something like this
				<a href="%1">xxxxx</a>, where %1 will be replaced by the path to
				the module/modulexxx/index.html in documentation folder.
			
			String fDocInsertStringTemplate
				The template for inserting the module documentation link in 
				OTHOME/builder/documentation/index.html file. In fDocInsertStringTemplate
						%1 is the link to the module index file
						%2 is the document title string(fDocTitle)
						%3 is the formatted document description
				For the links to be consistant, whoever changes the format of the 
				OTHOME/builder/documentation/index.html file is responsible for updating
				fDocInsertStringTemplate.
				Module developer should not changes fDocInsertStringTemplate. 
		
		
		Modification History:
			BM			9/97		Initial Version
		
		
		
		How to use and understand modularity:
		
		In general terms, the modularization of livelink is a push to make it poissible to
		add functionality to the server without modifying OpenText source code.
		
		To accomplish this, OpenText has created several `well known extension types'. A module
		may add any of these types of functionality to livelink without any modification of the
		base system. What follows is a table of the objects you might want to orphan, and a 
		description of the effects of orphaning them into your module.
		
		
			Objects you may want		Effect
			
			Configure RH				Orphan this from WebAdmins configure. This is what 
										allows your module to perform a separate installation
										and configuration (separate from the livelink install
										that is.)
										
			Request Handler				Lets you make request handlers that don't require 
										user to be authenticated with livelink
			
			LL Request Handler			Lets you make request handlers that do require a 
										valid username and password before they can be
										accessed
										
			DBModuleObject				Allows your module to add tables or views to the
										livelink schema (Please do not use this as an 
										opportunity to change our schema, or when you want
										to upgrade things may be difficult.)
										Scripts and Exec Pkg objects are also needed with 
										this orphan.
			
			LLNode						This allows you to add a node type to Livelink
			WebNode						The companion to a LLNode, this provides the web
										GUI for a node type
			
			LLVolume					This allows you to add a volume to Livelink
			WebVolume					The companion to a LLVolume, this provides the web
										GUI for a volume node
			
			WebNodeCmd					This allows you to provide 'custom action interfaces'
										for new node types (each of these will probably need
										a request handler 'back end' which will perform the 
										"work" on behalf of the WebNodeCmd.)
			
			AdminLinks					This allows you to add items to the LLNavBar or to 
										the page displayed by the ll.admin request handler.
		
			Subsystem					This is a registration object --> if you have many
										objects that should be 'herded together' or marshaled
										in some way, create and orphan of this.
		
		It is also quite possible that a module will load a dropin class. In this way, a module
		can add C++ builtins and new datatypes to the OScript language in order to perform its
		tasks.
		
		During the development of your module, you may need to understand the file system
		layout, or the format of a module's .ini file. Perhaps the best way is through example.
		A module's .ini file is created by the method `0 DumpModuleConfigToFile' located in this
		object. The layout of a module's files inside the livelink hierarchy can be gleaned from 
		the layout of the webwork or webwfp modules.
		
		A "shrink wrapped module" will be first noticed by Livelink when it is placed in the
		"staging" folder. At this point, the administrator of the server can use the request
		handler Admin.installModule to see that the module is waiting to be installed.
		
		If the admin chooses to install the module, (and the module's dependencies which are
		read from the module's .ini file are satisfied) then the module's files get moved to
		the 'module' folder. Next, the module's ospaces are opened and opentext.ini is told 
		that the module is to be considered installed, then the module's configure request 
		handler is called (based on the URL specified in the .ini file).
		
		After this configure request handler finishes (moving files, doing database things, etc)
		the module installation process is complete.
		
		When it is time to upgrade a module, the upgrade arrives just like a new module (replacing
		the old version in the 'staging' folder). At this point, the request handler 
		admin.installmodule will list the module as 'waiting to be upgraded'. If the Administrator
		chooses to upgrade the module, the old modules files will be removed from the places they
		were copied to, and the folder full of (old) module stuff will be deleted. The new module
		will be moved from 'staging' into module and just like during module's install, the configure 
		request handler will be called.
		
		Finally one may remove a module (losing the associated data and breaking other modules 
		that depend on it). This can be done (coming soon) from admin.removeModule.
		
		
		Definitions:
		
		Module			May refer to module object (one of which you are reading the documentation
						feature.) May refer to the things a module is responsible for marshaling.
						Most modules will be composed of one or more ospaces along with an xdb 
						(or several).
		
		RequestHandler	The object that typically has Execute, and SetPrototype features overridden.
						This object is responsible for handling all http requests that contain a given
						value for "func".
		
		Subsystem		This object is a place of registration where all objects of a given type 
						leave a signature so that unrelated code may find them.
						
		.ini file		Built using filePrefs builtins. For creation and maintnence, see FilePrefs 
						object in the kernel ospace.
						
				 
		
		How to install documentation for a module
		=========================================
			1) Create a documentation directory under module directory. For example, xxxmodule\documentation\
					Now, you may have ospace, html, help, support and documentation, totally 5 directories under module.
			
			2) Create an index.html file as the entry point to your documentation. put it in the documentation
					directory you just created. Also put all your documentation files in the documentation directory.
			
			3) Override the .fDocTitle to the title of your module. This title will appear in the main documentation
					page for builder(OTHOME/builder/documentation/index.html).
			
			4) Override the fDocDescription. This description will appear under the title in the main documentation
					page for builder. If you want to put a hyperlink in the description, you can do something like this
				<a href="%1">xxxxxdescription</a>, where %1 will be replaced by the path to the index.html file automatically
				when user installs the module. You only need to change the xxxxxdescription part.
			
			Note: 
					a) You must have builder installation in order to have documentation installed.
					b) Documentation installation does 2 things: it copies your documentation to 
						OTHOME/builder/documentation/module/xxxmodule/ and puts a link to your documenation in 
						OTHOME/builder/documentation/index.html.
					c) Module uninstallation does the reverse
		
		#endif
	
	endscript
	
	script fHistory
		
		#ifdef DOC
		
		History of changes:
		
		
		#endif
	
	endscript
end
