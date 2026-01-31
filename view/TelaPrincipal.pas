unit TelaPrincipal;

interface

uses
  UBtnCustom,
  Service.API,
  Model.Paises,
  System.Generics.Collections,
  Winapi.Windows, Winapi.Messages,
  System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.ExtCtrls,
  Vcl.Imaging.pngimage, Vcl.Buttons;

type
  TTfrmPrincipal = class(TForm)
    pnlPrincipal: TPanel;
    pnlHeader: TPanel;
    lblTitle: TLabel;
    imgGlobo: TImage;
    pnlBody: TPanel;
    pnlHeaderSearch: TPanel;
    lblSearch: TLabel;
    imgLupa: TImage;
    edtSearchCountry: TEdit;
    myspdbtnConsult: TMySpeedButton;
    pnlSearchCountry: TPanel;
    GroupBox1: TGroupBox;
    lblOOfficialName: TLabel;
    lblCapital: TLabel;
    lblRegion: TLabel;
    lblPopulation: TLabel;
    lblCurrency: TLabel;
    pnlSearchCountry1: TPanel;
    edtSearchName: TEdit;
    pnlSearchCapital: TPanel;
    edtSearchCapital: TEdit;
    pnlSearchRegion: TPanel;
    edtSearchRegion: TEdit;
    pnlSearchPopulation: TPanel;
    edtSearchPopulation: TEdit;
    pnlSearchCurrency: TPanel;
    edtSearchCurrency: TEdit;
    procedure Formshow(Sender: TObject);
    procedure myspdbtnConsultClick(Sender: TObject);
    procedure DemonstrarDadosPaises(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  TfrmPrincipal: TTfrmPrincipal;

implementation

{$R *.dfm}

procedure TTfrmPrincipal.DemonstrarDadosPaises(Sender: TObject);
var
  Service: TApiService;
  ListaPaises: TObjectList<TPaisesModel>;
  Pais: TPaisesModel;
begin
  if Trim(edtSearchCountry.Text) = '' then
  begin
    ShowMessage('Informe um país para pesquisa.');
    Exit;
  end;

  Service := TApiService.Create;
  try
    ListaPaises := Service.ObterDadoPais(edtSearchCountry.Text);
    try
      if ListaPaises.Count = 0 then
      begin
        ShowMessage('Nenhum país encontrado.');
        Exit;
      end;

      Pais := ListaPaises[0];
      edtSearchName.Text       := Pais.Name;
      edtSearchCapital.Text    := Pais.Capital;
      edtSearchRegion.Text     := Pais.Region;
      edtSearchPopulation.Text := FormatFloat('#,##0', Pais.Population);
      edtSearchCurrency.Text   := Pais.Currency;
    finally
      ListaPaises.Free;
    end;
  except
    on E: Exception do
      ShowMessage(E.Message);
  end;

  Service.Free;
end;

procedure TTfrmPrincipal.FormShow(Sender: TObject);
begin
  lblTitle.Font.Style := [fsBold];
end;

procedure TTfrmPrincipal.myspdbtnConsultClick(Sender: TObject);
begin
   DemonstrarDadosPaises(Sender);
end;


end.
