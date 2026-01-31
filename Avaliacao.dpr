program Avaliacao;

uses
  Vcl.Forms,
  TelaPrincipal in 'view\TelaPrincipal.pas' {TfrmPrincipal};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TTfrmPrincipal, TfrmPrincipal);
  Application.Run;
end.
