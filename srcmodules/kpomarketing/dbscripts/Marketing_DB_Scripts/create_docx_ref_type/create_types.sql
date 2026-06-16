delete from DocXRefTyp WHERE DocXRefTyp = 'MARKETING_DOCUMENT' or DocXRefTyp = 'DOCUMENT_MARKETING';

insert into DocXRefTyp ([DocXRefTyp],[RelatedCode],[DisabledFlag],[HoldID] ) values( 'MARKETING_DOCUMENT','DOCUMENT_MARKETING', 0, null );
insert into DocXRefTyp ([DocXRefTyp], [RelatedCode],[DisabledFlag],[HoldID] ) values( 'DOCUMENT_MARKETING','MARKETING_DOCUMENT', 0, null );
