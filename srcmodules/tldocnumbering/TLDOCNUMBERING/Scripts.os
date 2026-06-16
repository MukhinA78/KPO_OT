package TLDOCNUMBERING

public object Scripts inherits TLDOCNUMBERING::TLdocnumberingRoot

	public		Object	MSSQL = TLDOCNUMBERING::Scripts::MSSQL
	public		Object	Oracle = TLDOCNUMBERING::Scripts::Oracle


	script tldocnumbering_drop
		
		#ifdef COMPILEME
		
		drop table %Prefix%CN_Sequences
		/
		
		drop table %Prefix%CN_Attributes
		/
		
		delete from %Prefix%KIni where IniKeyword = '%IniKeyword%'
		/
		
		%commit_command%
		/
		
		#endif
	endscript
	
	script tldocnumbering_sql
		
		#ifdef COMPILEME
		
		create table %Prefix%CN_Sequences
		(
			Id						%type_identity%,
			CategoryId				%type_int%			%not_null%,
			AttributeId				%type_int%			%not_null%,
			DataId					%type_int%			%not_null%,
			SequenceNo				%type_int%			%not_null%,
			SubDrawing				%type_int%			%not_null%,
			CompleteNumber			%type_char_128%		%null%
		)
		/
		
		create table %Prefix%CN_Attributes
		(
			SequenceId				%type_int%			%not_null%,
			AttributeId				%type_int%			%not_null%,
			AttributeValue			%type_char_128%		%null%
		)
		/
		
		insert into %Prefix%KIni
		values(	'%IniSection%',	'%IniKeyword%',	'{5,1,0}' )
		/
		%commit_command%
		/
		
		#endif
		
	endscript
end
