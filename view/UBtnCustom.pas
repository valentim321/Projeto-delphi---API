unit UBtnCustom;

interface

uses
  System.Classes, System.SysUtils,
  Winapi.Windows, Winapi.Messages,
  Vcl.Graphics, Vcl.Controls, Vcl.Buttons, Vcl.ImgList;

type
  TMySpeedButton = class(TSpeedButton)
  private
    FButtonColor: TColor;
    FHoverColor: TColor;
    FHoverColorSet: Boolean;
    FCurrentColor: TColor;
    FIsHover: Boolean;
    FIsPressed: Boolean;
    FImages: TCustomImageList;
    FImageIndex: Integer;
    FImageSpacing: Integer;
    procedure SetButtonColor(const Value: TColor);
    procedure SetHoverColor(const Value: TColor);
    procedure SetImages(const Value: TCustomImageList);
    procedure SetImageIndex(const Value: Integer);
    procedure SetImageSpacing(const Value: Integer);
    procedure UpdateCurrentColor;
  protected
    procedure Paint; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure CMMouseEnter(var Msg: TMessage); message CM_MOUSEENTER;
    procedure CMMouseLeave(var Msg: TMessage); message CM_MOUSELEAVE;
  public
    constructor Create(AOwner: TComponent); override;
  published
    property ButtonColor: TColor read FButtonColor write SetButtonColor default clHighlight;
    property HoverColor: TColor read FHoverColor write SetHoverColor;
    property Flat default True;
    property Caption;
    property Font;
    property Images: TCustomImageList read FImages write SetImages;
    property ImageIndex: Integer read FImageIndex write SetImageIndex default -1;
    property ImageSpacing: Integer read FImageSpacing write SetImageSpacing default 10;
    property OnClick;
  end;

procedure Register;

implementation

procedure Register;
begin
  RegisterComponents('Custom Components', [TMySpeedButton]);
end;

// Função para clarear/escurecer cor
function AdjustColor(AColor: TColor; Delta: Integer): TColor;
var
  R, G, B: Integer;
  RGBColor: Longint;
begin
  RGBColor := ColorToRGB(AColor);
  R := GetRValue(RGBColor) + Delta;
  G := GetGValue(RGBColor) + Delta;
  B := GetBValue(RGBColor) + Delta;

  if R < 0 then R := 0 else if R > 255 then R := 255;
  if G < 0 then G := 0 else if G > 255 then G := 255;
  if B < 0 then B := 0 else if B > 255 then B := 255;

  Result := RGB(R, G, B);
end;

// Construtor
constructor TMySpeedButton.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Flat := True;
  FButtonColor := clHighlight;
  FHoverColor := clNone;
  FHoverColorSet := False;
  FImageIndex := -1;
  FImageSpacing := 12;
  FIsHover := False;
  FIsPressed := False;
  UpdateCurrentColor;
end;

// Setters
procedure TMySpeedButton.SetButtonColor(const Value: TColor);
begin
  if FButtonColor <> Value then
  begin
    FButtonColor := Value;
    UpdateCurrentColor;
    Invalidate;
  end;
end;

procedure TMySpeedButton.SetHoverColor(const Value: TColor);
begin
  FHoverColor := Value;
  FHoverColorSet := True;
  UpdateCurrentColor;
  Invalidate;
end;

procedure TMySpeedButton.SetImages(const Value: TCustomImageList);
begin
  if FImages <> Value then
  begin
    FImages := Value;
    Invalidate;
  end;
end;

procedure TMySpeedButton.SetImageIndex(const Value: Integer);
begin
  if FImageIndex <> Value then
  begin
    FImageIndex := Value;
    Invalidate;
  end;
end;

procedure TMySpeedButton.SetImageSpacing(const Value: Integer);
begin
  if FImageSpacing <> Value then
  begin
    FImageSpacing := Value;
    Invalidate;
  end;
end;

// Atualiza cor dependendo do estado
procedure TMySpeedButton.UpdateCurrentColor;
begin
  if FIsPressed then
    FCurrentColor := AdjustColor(FButtonColor, -40)
  else if FIsHover then
  begin
    if FHoverColorSet then
      FCurrentColor := FHoverColor
    else
      FCurrentColor := AdjustColor(FButtonColor, 30);
  end
  else
    FCurrentColor := FButtonColor;
end;

// Eventos de mouse
procedure TMySpeedButton.CMMouseEnter(var Msg: TMessage);
begin
  inherited;
  FIsHover := True;
  UpdateCurrentColor;
  Invalidate;
end;

procedure TMySpeedButton.CMMouseLeave(var Msg: TMessage);
begin
  inherited;
  FIsHover := False;
  UpdateCurrentColor;
  Invalidate;
end;

procedure TMySpeedButton.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited;
  FIsPressed := True;
  UpdateCurrentColor;
  Invalidate;
end;

procedure TMySpeedButton.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited;
  FIsPressed := False;
  UpdateCurrentColor;
  Invalidate;
end;

// Paint personalizado com centralização automática
procedure TMySpeedButton.Paint;
var
  R: TRect;
  Flags: Cardinal;
  ImgSize, IconLeft, IconTop: Integer;
  TextRect: TRect;
  TotalWidth, TextWidth: Integer;
begin
  R := ClientRect;

  // Fundo arredondado
  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := FCurrentColor;
  Canvas.Pen.Color := FCurrentColor;
  Canvas.RoundRect(R.Left, R.Top, R.Right, R.Bottom, 10, 10);

  // Fonte
  Canvas.Font.Assign(Font);
  Canvas.Brush.Style := bsClear;
  Flags := DT_SINGLELINE or DT_VCENTER or DT_LEFT;

  // Calcula largura do texto
  TextWidth := Canvas.TextWidth(Caption);
  TotalWidth := TextWidth;

  // Posição inicial (centraliza conjunto ícone + texto)
  IconLeft := (Width - TotalWidth) div 2;
  if (FImages <> nil) then
  IconTop := (Height - FImages.Height) div 2
  else
  IconTop := 0;

  // Desenha texto
  TextRect := Rect(IconLeft, 0, Width, Height);
  DrawText(Canvas.Handle, PChar(Caption), -1, TextRect, Flags);
end;

end.

