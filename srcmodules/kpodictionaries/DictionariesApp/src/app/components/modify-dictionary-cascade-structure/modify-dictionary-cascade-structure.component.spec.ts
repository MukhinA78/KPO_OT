import { ComponentFixture, TestBed } from '@angular/core/testing';

import { ModifyDictionaryCascadeStructureComponent } from './modify-dictionary-cascade-structure.component';

describe('ModifyDictionaryRecordComponent', () => {
  let component: ModifyDictionaryCascadeStructureComponent;
  let fixture: ComponentFixture<ModifyDictionaryCascadeStructureComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [ModifyDictionaryCascadeStructureComponent]
    })
    .compileComponents();

    fixture = TestBed.createComponent(ModifyDictionaryCascadeStructureComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
