unit Unit1;

interface

uses
  Windows, Messages, System.Types, SysUtils, Classes, Graphics, Controls, Forms, Dialogs, Menus,
  StdCtrls, ComCtrls, ExtCtrls, ImgList, ShellAPI,
  Buttons, StrUtils, Vcl.CheckLst, Vcl.VirtualImageList, Vcl.ImageCollection,
  Vcl.BaseImageCollection, System.ImageList, Vcl.Imaging.pngimage, Vcl.WinXCtrls,
  {BOTÃO STEAM - 01/03}
  BotaoSteam;

type
//-----------------------------------
Campos = Array[1..8] of String;
//-----------------------------------

var
//--------------------------------
id:Integer;
Map_Global,Nome_DLC_Global:String;
//--------------------------------
{PHOBOS MODE - 01/02}
Phobos_Ativo:Boolean = False; //liga no About (10 cliques na imagem)
//--------------------------------
{VARIÁVEIS GLOBAIS}
//------------------------------------------------------------------------
IP_Externo_Global,IP_Interno_Global:String;
Caminho_Global,Pasta_INI_Global,DosBox_EXE_Global,ZDoom_EXE_Global:String;
DoomSkin_Global,DoomMod_Global,DoomDM_Global,Game_EXE_Global:String;
EPI_Global_DLC,CAP_Global_DLC:Integer;
Config_Game_Global,VarParametro_Global,LogoAtual_Global:String;

UltimoGrupoCores: Integer = -1;

Array_SIGIL_DLC_Name: Array [0..4] of String;
//Array_SIGIL_DLC_Name[0] - WAD SIGIL
//Array_SIGIL_DLC_Name[1] - MP3 SIGIL
//Array_SIGIL_DLC_Name[2] - WAD SIGIL 2
//Array_SIGIL_DLC_Name[3] - MP3 SIGIL 2
//------------------------------------------------------------------------

//----------------------
{QUAKEWORLD}
//----------------------
CoolStuff_Global:String;
Fecha_ESC:Boolean;
//----------------------

//--------------------------------
{DEFAULT STEAM  13112}
{DEFAULT STEAM -39312}
//--------------------------------
Mouse_Global:Integer;
MouseAnalogX,MouseAnalogY:Integer;
//--------------------------------

type
  TForm1_DGL = class(TForm)
    MainMenu1: TMainMenu;
    Menu_Arquivo: TMenuItem;
    Menu_Sair: TMenuItem;
    StatusBar1: TStatusBar;
    Panel_Status: TPanel;
    IMG_STATUS: TImage;
    Panel_Icones: TPanel;
    Menu_Debug: TMenuItem;
    linha02: TBevel;
    linha01: TBevel;
    Menu_Sobre: TMenuItem;
    Timer_MonitoraAPP: TTimer;
    loading_panel: TPanel;
    Menu_Firewall: TMenuItem;
    Menu_Site: TMenuItem;
    Menu_Opcoes: TMenuItem;
    Menu_Ajuda: TMenuItem;
    N1: TMenuItem;
    Label_Controle: TLabel;
    Label_Sense: TLabel;
    PopupMenu1: TPopupMenu;
    popup_pasta: TMenuItem;
    config_menu: TMenuItem;
    Label_Brutal: TLabel;
    LoadingMod: TOpenDialog;
    Label_Opcoes: TLabel;
    Label_DM: TLabel;
    popup_qw: TMenuItem;
    popup_sa: TMenuItem;
    popup_de: TMenuItem;
    menu_linha: TMenuItem;
    popup_commit: TMenuItem;
    Label_QuakeServer: TLabel;
    img_fundo: TImage;
    img_game: TImage;
    gif_dos: TLabel;
    GroupIP: TGroupBox;
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    check_single: TRadioButton;
    check_servidor: TRadioButton;
    check_cliente: TRadioButton;
    Panel1: TPanel;
    player_name: TEdit;
    cont_seta: TUpDown;
    Label_Name: TLabel;
    popup_qsp: TMenuItem;
    menu_linha2: TMenuItem;
    Menu_Linha_Idioma: TMenuItem;
    Menu_Idioma: TMenuItem;
    Idioma_Auto: TMenuItem;
    Idioma_Por: TMenuItem;
    Idioma_Eng: TMenuItem;
    ip_local: TEdit;
    ip_internet: TEdit;
    ip_porta: TEdit;
    cont_player: TEdit;
    combo_color: TComboBox;
    combo_doom: TComboBox;
    Timer1: TTimer;
    Timer2: TTimer;
    lvJogos: TListView;
    gif_texto: TLabel;
    ImageCollection3: TImageCollection;
    Refresh_Internet: TButton;
    Refresh_Lan: TButton;
    VirtualImageList3: TVirtualImageList;
    RxControle: TToggleSwitch;
    RxSense: TToggleSwitch;
    RxBrutal: TToggleSwitch;
    RxOpcoes: TToggleSwitch;
    RxDM: TToggleSwitch;
    RxQuakeServer: TToggleSwitch;
    procedure lvJogosSelectItem(Sender: TObject; Item: TListItem; Selected: Boolean);
    procedure lvJogosDrawItem(Sender: TCustomListView; Item: TListItem;
      Rect: TRect; State: TOwnerDrawState);
    procedure lvJogosDblClick(Sender: TObject);
    procedure lvJogosMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure Menu_SairClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure Menu_DebugClick(Sender: TObject);
    procedure Menu_SobreClick(Sender: TObject);
    procedure Timer_MonitoraAPPTimer(Sender: TObject);
    procedure FormDblClick(Sender: TObject);
    procedure Menu_FirewallClick(Sender: TObject);
    procedure Menu_SiteClick(Sender: TObject);
    procedure Idioma_AutoClick(Sender: TObject);
    procedure Idioma_PorClick(Sender: TObject);
    procedure Idioma_EngClick(Sender: TObject);
    procedure popup_pastaClick(Sender: TObject);
    procedure config_menuClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure popup_qwClick(Sender: TObject);
    procedure popup_saClick(Sender: TObject);
    procedure popup_deClick(Sender: TObject);
    procedure popup_commitClick(Sender: TObject);
    procedure abfIntegerEdit1Enter(Sender: TObject);
    procedure combo_colorDrawItem(Control: TWinControl; Index: Integer;
      Rect: TRect; State: TOwnerDrawState);
    procedure combo_colorChange(Sender: TObject);
    procedure combo_doomChange(Sender: TObject);
    procedure ip_localKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure ip_localKeyPress(Sender: TObject; var Key: Char);
    procedure ip_localKeyUp(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure abfIntegerEdit1Change(Sender: TObject);
    procedure abfIntegerEdit1KeyPress(Sender: TObject; var Key: Char);
    procedure abfIntegerEdit1KeyUp(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure check_singleClick(Sender: TObject);
    procedure check_servidorClick(Sender: TObject);
    procedure RadioButton3Click(Sender: TObject);
    procedure player_nameChange(Sender: TObject);
    procedure btn_startClick(Sender: TObject);
    procedure popup_qspClick(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
    procedure Timer2Timer(Sender: TObject);
    procedure Refresh_LanClick(Sender: TObject);
    procedure Refresh_InternetClick(Sender: TObject);
    procedure RxControleClick(Sender: TObject);
    procedure RxSenseClick(Sender: TObject);
    procedure RxBrutalClick(Sender: TObject);
    procedure RxOpcoesClick(Sender: TObject);
    procedure RxDMClick(Sender: TObject);
    procedure RxQuakeServerClick(Sender: TObject);
  private
    { Private declarations }
    phobos_mode: TImage;   // criado em tempo de execução
    procedure AtualizarBadgePhobos;
    procedure PulsarBadge(Sender: TObject);
    procedure DpiMudou(Sender: TObject; OldDPI, NewDPI: Integer);
    procedure WMMeasureItem(var Msg: TWMMeasureItem); message WM_MEASUREITEM;
  public
    { Public declarations }
  Arquivo_DOSBOX_Fisico:TStringList;
  {BOTÃO STEAM - 02/03}
  btn_start: TBotaoSteam;
  procedure ConfirmaFechar(Sender: TObject; var CanClose: Boolean);
  end;

var
Form1_DGL: TForm1_DGL;

//-----------------------------------
{DADOS DOS GAME LAUNCHER - VARIÁVEIS}
DGL_EXE_Global,
DGL_RAIZ_Global,
DGL_VERSAO_Global,
DGL_BLOG_Global:String;
//-----------------------------------

const

Array_Games: Array[1..12] of Campos =
(  {1}  {2}                                      {3}                {4}              {5}              {6}                   {7}      {8}
  ('01','Blood - One Unit Whole Blood'          ,'DOS\BLOOD\'      ,'commit.exe'    ,'cryptic.exe'   ,'BLOOD.cfg'          ,'DOSBOX','213' ),
  ('02','Constructor'                           ,'DOS\CONSTRUCTOR\','game.exe'      ,'game.exe'      ,'SETTINGS\SYSTEM.ini','DOSBOX','213' ),
  ('03','DooM - The Ultimate DooM'              ,'DOS\DOOM\'       ,'doom.wad'      ,'doom.wad'      ,'doom.ini'           ,'ZDOOM' ,'5029'),
  ('04','DooM II - Hell on Earth'               ,'DOS\DOOM2\'      ,'doom2.wad'     ,'doom2.wad'     ,'doom2.ini'          ,'ZDOOM' ,'5029'),
  ('05','Duke Nukem 3D - Atomic Edition'        ,'DOS\DUKE3D\'     ,'commit.exe'    ,'duke3d.exe'    ,'duke3d.cfg'         ,'DOSBOX','213' ),
  ('06','Heretic - Shadow of the Serpent Riders','DOS\HERETIC\'    ,'heretic.wad'   ,'heretic.wad'   ,'Heretic.ini'        ,'ZDOOM' ,'5029'),
  ('07','HeXen - Beyond Heretic'                ,'DOS\HEXEN\'      ,'hexen.wad'     ,'hexen.wad'     ,'hexen.ini'          ,'ZDOOM' ,'5029'),
  ('08','Quake'                                 ,'DOS\QUAKE\'      ,'quakespasm.exe','quakespasm.exe','config.cfg'         ,'SPASM' ,'666' ),
  ('09','Rise of the Triad - Dark War'          ,'DOS\ROTT\'       ,'setup.exe'     ,'rott.exe'      ,'setup.rot'          ,'DOSBOX','213' ),
  ('10','Shadow Warrior'                        ,'DOS\SW\'         ,'commit.exe'    ,'sw.exe'        ,'SW.cfg'             ,'DOSBOX','213' ),
  ('11','Warcraft II - Beyond the Dark Portal'  ,'DOS\WAR2\'       ,'war2.exe'      ,'war2.exe'      ,'war2.ini'           ,'DOSBOX','213' ),
  ('12','Wolfenstein 3D'                        ,'DOS\WOLF3D\'     ,'Wolf3D.pk7'    ,'Wolf3D.pk7'    ,'Wolf3D.ini'         ,'ZDOOM' ,'5029')
);

{PADRÃO MOUSE - BLOOD E DUKE NUKEM}
ID_MouseAnalogX = 8112;
ID_MouseAnalogY = 20312;

{PADRÃO MOUSE - SHADOW WARRIOR}
SW_MouseAnalogX = 26112;
SW_MouseAnalogY = 52312;

implementation

uses IniFiles, Funcoes, About, QUAKE_NameFun, Mouse_Sense, Language,
     NO_DOSBOX_Bind, ZDOOM_Bind, DOSBOX_Bind_FPS, QUAKE_Bind, UIUtils, Instalador,
     Winapi.GDIPAPI, Winapi.GDIPOBJ, System.Math;

//selo no estilo "status online": Brilho vai de 0 (apagado) a 1 (aceso)
procedure DesenharBadgePhobos(Img: TImage; H: Integer; Brilho: Single);
const
  TEXTO = 'PHOBOS MODE';
var
  Bmp: TBitmap;
  G: TGPGraphics;
  Pincel: TGPSolidBrush;
  W, XTexto, Espaco: Integer;
  CX, CY, Raio: Single;

  procedure Circulo(Escala: Single; Alfa: Integer);
  var
    R: Single;
  begin
    R := Raio * Escala;
    Pincel.SetColor(MakeColor(Alfa, 255, 140, 30));
    G.FillEllipse(Pincel, CX - R, CY - R, 2 * R, 2 * R);
  end;

begin
  Bmp := TBitmap.Create;
  try
    Bmp.PixelFormat := pf24bit;
    Bmp.Canvas.Font.Name := 'Consolas';
    Bmp.Canvas.Font.Height := -MulDiv(H, 58, 100);
    Bmp.Canvas.Font.Quality := fqClearTypeNatural;

    Espaco := H div 10;                 // espaço entre as letras
    XTexto := MulDiv(H, 105, 100);
    W := XTexto + Bmp.Canvas.TextWidth(TEXTO) + Length(TEXTO) * Espaco + H div 3;
    Bmp.SetSize(W, H);

    // fundo escuro com borda fina
    Bmp.Canvas.Brush.Color := TColor($00050A10);
    Bmp.Canvas.Pen.Color := TColor($00103050);
    Bmp.Canvas.Rectangle(0, 0, W, H);

    // bolinha com halo suave
    CX := H * 0.55;
    CY := H * 0.50;
    Raio := H * 0.17;
    G := TGPGraphics.Create(Bmp.Canvas.Handle);
    Pincel := TGPSolidBrush.Create(MakeColor(255, 255, 140, 30));
    try
      G.SetSmoothingMode(SmoothingModeAntiAlias);
      G.SetPixelOffsetMode(PixelOffsetModeHighQuality);
      Circulo(2.5, Round(12 * Brilho));
      Circulo(1.9, Round(25 * Brilho));
      Circulo(1.4, Round(50 * Brilho));
      Circulo(1.0, 110 + Round(145 * Brilho));
    finally
      Pincel.Free;
      G.Free;
    end;

    Bmp.Canvas.Brush.Style := bsClear;
    Bmp.Canvas.Font.Color := TColor($001E8CFF);   // laranja (BGR)
    SetTextCharacterExtra(Bmp.Canvas.Handle, Espaco);
    Bmp.Canvas.TextOut(XTexto, (H - Bmp.Canvas.TextHeight(TEXTO)) div 2, TEXTO);
    SetTextCharacterExtra(Bmp.Canvas.Handle, 0);

    Img.SetBounds(0, 0, W, H);
    Img.Picture.Assign(Bmp);
  finally
    Bmp.Free;
  end;
end;

procedure TForm1_DGL.AtualizarBadgePhobos;
var
  Brilho: Single;
  Painel: TWinControl;
begin
  if phobos_mode = nil then
    Exit;

  // pulso suave: um ciclo a cada 2 segundos
  Brilho := 0.5 + 0.5 * Sin((GetTickCount mod 2000) / 2000 * 2 * Pi);
  DesenharBadgePhobos(phobos_mode, MulDiv(18, CurrentPPI, 96), Brilho);

  // canto superior direito
  Painel := phobos_mode.Parent;
  Painel.SetBounds(ClientWidth - phobos_mode.Width - MulDiv(8, CurrentPPI, 96),
    MulDiv(6, CurrentPPI, 96), phobos_mode.Width, phobos_mode.Height);
  Painel.BringToFront;
end;

procedure TForm1_DGL.PulsarBadge(Sender: TObject);
begin
  AtualizarBadgePhobos;
end;

procedure TForm1_DGL.DpiMudou(Sender: TObject; OldDPI, NewDPI: Integer);
begin
  AtualizarBadgePhobos;
end;

var
Arquivo_INI:TIniFile;

{$R *.dfm}

//------------------------------------------------------------------------------
//------------------------------------------------------------------------------
function PT_MessageDlg( Topo_Caixa:String; Msg: string; AType: TMsgDlgType; AButtons:
  TMsgDlgButtons; IndiceHelp: LongInt; DefButton: TMOdalResult = mrNone): Word;
var
I:Integer;
Mensagem:TForm;
begin
Mensagem:=CreateMessageDialog(Msg,AType,Abuttons);
Mensagem.HelpContext:=IndiceHelp;

  with Mensagem do
  begin

    for i := 0 to ComponentCount - 1 do
    begin
      if (Components[i] is TButton) then
      begin
        if (TButton(Components[i]).ModalResult = DefButton) then
        begin
          ActiveControl:=TWincontrol(Components[i]);
        end;
      end;
    end;

    if Atype = mtConfirmation then
    Caption:=Lang_DGL(25)
    else
    if AType = mtWarning then
    Caption:=Lang_DGL(26)
    else
    if AType = mtError then
    Caption:=Lang_DGL(27)
    else
    if AType = mtInformation then
    Caption:=Lang_DGL(28)
    else
    if AType = mtCustom then
    Caption:=Topo_Caixa;

  end;

TButton(Mensagem.FindComponent('YES'   )).Caption:=Lang_DGL(29);
TButton(Mensagem.FindComponent('NO'    )).Caption:=Lang_DGL(30);
TButton(Mensagem.FindComponent('CANCEL')).Caption:=Lang_DGL(31);

Result:=Mensagem.ShowModal;
Mensagem.Free;
end;
//------------------------------------------------------------------------------
//------------------------------------------------------------------------------
function ResolveDebugPlayersUI(DefaultPlayers: Integer): Integer;
begin
Result := DefaultPlayers;

  case PT_MessageDlg(Lang_DGL(23), Lang_DGL(22), mtCustom, [mbYes, mbNo], 0) of
    6: Result := 1;
    7: Result := StrToIntDef(Form1_DGL.cont_player.Text, 2);
  end;
  
end;
//------------------------------------------------------------------------------
//------------------------------------------------------------------------------
function SelectMapUI: string;
begin
Seleciona_Fases;

  if Fecha_ESC then
  Result := ''
  else
  Result := Map_Global;
  
end;
//------------------------------------------------------------------------------
//------------------------------------------------------------------------------

procedure TForm1_DGL.FormActivate(Sender: TObject);
var
i:Integer;
begin
//-----------------------------------------------------------------------------------
DosBox_EXE_Global:=ExtractFilePath(Application.ExeName)+'CONFIG\bin\DOSBox.exe';
 ZDoom_EXE_Global:=ExtractFilePath(Application.ExeName)+'CONFIG\bin\zdoom\zdoom.exe';
Pasta_INI_Global :=ExtractFilePath(Application.ExeName)+'CONFIG\ini\';
//-----------------------------------------------------------------------------------
DoomSkin_Global:=Pasta_INI_Global+'\data\PHSKIN.WAD';

Form1_DGL.Caption:=Application.Title;

  {VERIFICA SE OS JOGOS ESTÃO NA PASTA CORRETAMENTE VERIFICANDO O .EXE}
  for i:=1 to Length(Array_Games) do
  begin
  Deleta_Lixo(Array_Games[i][3],Array_Games[i][5],Array_Games[i][4]);
  lvJogos.Items.Add.Caption := UpperCase(Array_Games[i][2]);


  end;
  // coluna = largura visivel (sem barra horizontal)
  lvJogos.Columns[0].AutoSize := False;
  lvJogos.Columns[0].Width := lvJogos.ClientWidth;

 //---------------------------------------------------------------------------
 {CARREGA DO ARQUIVO .INI O NOME DO JOGADOR SALVO ANTERIORMENTE}
 //---------------------------------------------------------------------------
 Arquivo_INI:=TIniFile.Create(ExtractFilePath(Application.ExeName)+'dos.ini');

 if not FileExists(ExtractFilePath(Application.ExeName)+'dos.ini') then
 begin
 player_name.Text:=UsuarioLogado;
 FirewallBatch;
 end
 else
 player_name.Text:=Arquivo_INI.ReadString('DOS','PLAYER_NAME','');
 //---------------------------------------------------------------------------

Panel_Icones.SetFocus;
end;

procedure TForm1_DGL.Menu_SairClick(Sender: TObject);
begin
Close;
end;

procedure TForm1_DGL.FormClose(Sender: TObject; var Action: TCloseAction);
begin
 //------------------------------------------------------------------------------------------
 if Length(Trim(player_name.Text)) > 0 then
 Arquivo_INI.WriteString('DOS','PLAYER_NAME',Trim(player_name.Text));
 //------------------------------------------------------------------------------------------
Arquivo_INI.Free;
Application.Terminate;
end;

procedure TForm1_DGL.lvJogosSelectItem(Sender: TObject; Item: TListItem;
  Selected: Boolean);
begin
  if (not Selected) or (Item = nil) then
    Exit;

  id := Item.Index + 1;
  Caminho_Global := ExtractFilePath(Application.ExeName) + Array_Games[id][3];
  Funcao_Config_Opcoes;
end;

procedure TForm1_DGL.lvJogosDrawItem(Sender: TCustomListView; Item: TListItem;
  Rect: TRect; State: TOwnerDrawState);
var
  R: TRect;
begin
  with lvJogos.Canvas do
  begin
    Font.Assign(lvJogos.Font);
    if odSelected in State then
      Brush.Color := TColor(RGB(205, 232, 255))
    else
      Brush.Color := lvJogos.Color;
    FillRect(Rect);

    // cinza = jogo nao instalado (continua clicavel)
    if JogoInstalado(Item.Index + 1) then
      Font.Color := clWindowText
    else
      Font.Color := TColor(RGB(170, 170, 170));

    R := Rect;
    R.Left := R.Left + MulDiv(6, CurrentPPI, 96);
    R.Right := R.Right - MulDiv(4, CurrentPPI, 96);
    Brush.Style := bsClear;
    Windows.DrawText(Handle, PChar(Item.Caption), -1, R,
      DT_SINGLELINE or DT_VCENTER or DT_END_ELLIPSIS or DT_NOPREFIX);
    Brush.Style := bsSolid;

    if odFocused in State then
      Windows.DrawFocusRect(Handle, Rect);
  end;
end;

procedure TForm1_DGL.Menu_DebugClick(Sender: TObject);
var
i:Integer;
begin
MostrarFundo('default');
//----------------------------------------
lvJogos.Items.Clear;
img_game.Picture.Graphic:=Nil;
StatusBar1.Panels[1].Text:='';
IMG_STATUS.Picture:=Nil;
gif_dos.Visible:=True;
//----------------------------------------
label_name.Enabled :=False;
player_name.Enabled:=False;
cont_player.Enabled:=False;
cont_seta.Enabled  :=False;
//----------------------------------------
ip_local.Text      :='0.0.0.0';
ip_local.Enabled   :=False;
ip_internet.Text   :='0.0.0.0';
ip_internet.Enabled:=False;
ip_porta.Text      :='0';
ip_porta.Enabled   :=False;
//----------------------------------------
check_single.Enabled    :=False;
check_servidor.Enabled  :=False;
check_cliente.Enabled   :=False;
Refresh_Lan.Enabled     :=False;
Refresh_Internet.Enabled:=False;
//----------------------------------------
combo_color.Visible:=False;
combo_doom.Visible :=False;
//----------------------------------------
RxControle.Visible       :=False;
Label_Controle.Visible   :=False;
RxSense.Visible          :=False;
Label_Sense.Visible      :=False;
RxBrutal.Visible         :=False;
Label_Brutal.Visible     :=False;
RxOpcoes.Visible         :=False;
Label_Opcoes.Visible     :=False;
RxDM.Visible             :=False;
Label_DM.Visible         :=False;
RxQuakeServer.Visible    :=False;
Label_QuakeServer.Visible:=False;
//----------------------------------------
btn_start.Enabled :=False;
Panel_Icones.SetFocus;
//----------------------------------------

//------------------------------------------------------------------------------------------------
{DEBUG MODE}
//------------------------------------------------------------------------------------------------
if menu_debug.Checked = True then
begin
StatusBar1.Panels[1].Text:=Application.ExeName;
MostrarStatus(3);

  for i:=1 to Length(Array_Games) do
  begin
  lvJogos.Items.Add.Caption := Array_Games[i][1]+' ; '+Array_Games[i][3]+' ; '+Array_Games[i][4]+' ; '+Array_Games[i][5]+' ; '+Array_Games[i][6];
  end;
//------------------------------------------------------------------------------------------------
end
else
begin
//------------------------------------------------------------------------------------------------
{VOLTA AO NORMAL}
//------------------------------------------------------------------------------------------------
  for i:=1 to Length(Array_Games) do
  begin
  lvJogos.Items.Add.Caption := UpperCase(Array_Games[i][2]);
  end;
//------------------------------------------------------------------------------------------------
end;
// coluna = largura visivel (sem barra horizontal)
lvJogos.Columns[0].AutoSize := False;
lvJogos.Columns[0].Width := lvJogos.ClientWidth;

end;

procedure TForm1_DGL.Menu_SobreClick(Sender: TObject);
var
  Painel: TPanel;
  Pulso: TTimer;
begin
Application.CreateForm(TForm7_About, Form7_About);
Form7_About.ShowModal;
Form7_About.Free;

  {PHOBOS MODE - 02/02}
  //so atualiza a tela depois que o About fechou (o Form1 ja pode receber foco)
  if Phobos_Ativo and (phobos_mode = nil) then
  begin
  //troca o fundo pela lua antes de qualquer outra coisa
  MostrarFundo('phobos');
  img_fundo.Repaint;

  //cria o selo ao lado do campo de nome, alinhado à direita
  //o painel garante que o selo fique por cima dos outros controles
  Painel := TPanel.Create(Self);
  Painel.Parent := Self;
  Painel.BevelOuter := bvNone;
  Painel.ParentBackground := False;
  Painel.DoubleBuffered := True;

  phobos_mode := TImage.Create(Self);
  phobos_mode.Parent := Painel;
  AtualizarBadgePhobos;
  OnAfterMonitorDpiChanged := DpiMudou;

  Pulso := TTimer.Create(Self);
  Pulso.Interval := 50;
  Pulso.OnTimer := PulsarBadge;

    if (id > 0) and (not Menu_Debug.Checked) then
    Funcao_Config_Opcoes;
  end;
end;

procedure TForm1_DGL.lvJogosDblClick(Sender: TObject);
begin
  if (lvJogos.Selected <> nil) and
     (btn_start.Estilo = esJogar) and
     btn_start.Enabled and (not Menu_Debug.Checked) then
    btn_startClick(Sender);
end;

procedure TForm1_DGL.Timer1Timer(Sender: TObject);
var
  Base: string;
begin

  if not gif_dos.Visible then
    Exit;

  if Phobos_Ativo then
    Base := 'C:\>phobos.exe'
  else
    Base := 'C:\>';

  if gif_dos.Caption = Base + '_' then
    gif_dos.Caption := Base + ' '
  else
    gif_dos.Caption := Base + '_';

end;

procedure TForm1_DGL.Timer2Timer(Sender: TObject);
{ANIMACAO PONTOS GIF_TEXTO - 01/03}
var
Base: String;
N, LarguraPonto, LarguraEspaco: Integer;
begin

  if not loading_panel.Visible then
  Exit;

Base := Lang_DGL(38);

gif_texto.AutoSize := False;
gif_texto.Alignment := taCenter;
gif_texto.Canvas.Font.Assign(gif_texto.Font);
gif_texto.Width := gif_texto.Canvas.TextWidth(Base + '...') + 4;

{ANIMACAO PONTOS GIF_TEXTO - 02/03}
N := (gif_texto.Tag + 1) mod 4;
gif_texto.Tag := N;
gif_texto.Caption := Base + StringOfChar('.', N) + StringOfChar(' ', 3 - N);

{ANIMACAO PONTOS GIF_TEXTO - 03/03}
LarguraPonto := gif_texto.Canvas.TextWidth('.');
LarguraEspaco := gif_texto.Canvas.TextWidth(' ');
gif_texto.Left := (loading_panel.Width - gif_texto.Width) div 2
                  + ((3 - N) * (LarguraEspaco - LarguraPonto)) div 2;

end;

procedure TForm1_DGL.Timer_MonitoraAPPTimer(Sender: TObject);
begin
Timer_MonitoraAPP.Interval:=1000;

if (id = 8) then
begin
  if AppAberto('qw_panel.exe') and (not AppAberto('qwcl.exe')) and (RxQuakeServer.State = tssOff) then
  Fecha_EXE(Caminho_Global + 'qw_panel.exe');
end;

  if not (AppAberto(Array_Games[id][7]+'.exe') or
          AppAberto('qwcl.exe') or
          AppAberto('qw_panel.exe') or
          AppAberto(Array_Games[id][4])) then
  begin
  Form1_DGL.ClientHeight:=MulDiv(461, CurrentPPI, 96);
  Form1_DGL.ClientWidth :=MulDiv(633, CurrentPPI, 96);
  Form1_DGL.Left:=(Screen.Width  div 2)-(Form1_DGL.Width  div 2);
  Form1_DGL.Top :=(Screen.Height div 2)-(Form1_DGL.Height div 2);

    //--------------------------------------------------------------------
    {DEBUG MODE - DOSBOX}
    //--------------------------------------------------------------------
    if menu_debug.Checked = False then
    Deleta_Lixo(Array_Games[id][3],Array_Games[id][5],Array_Games[id][4]);
    //--------------------------------------------------------------------

  btn_start.Caption:=Lang_DGL(14);
  Config_Tela(True);
  Timer_MonitoraAPP.Enabled:=False;
  Timer_MonitoraAPP.Interval:=4000;
  end;

end;

procedure TForm1_DGL.RxQuakeServerClick(Sender: TObject);
begin

  if RxQuakeServer.State = tssOn then
  begin
  EPI_Global_DLC:=1;
  MostrarLogo('08S');
  end
  else
  MostrarLogo('08');

UIUtils.SetEnabled(Label_Opcoes, RxQuakeServer.State = tssOff);
UIUtils.SetEnabled(RxOpcoes    , RxQuakeServer.State = tssOff);
UIUtils.SetVisible(combo_color , RxQuakeServer.State = tssOff);

ActiveControl:=Nil;
end;

procedure TForm1_DGL.RxDMClick(Sender: TObject);
begin

  if RxDM.State = tssOn then
  begin
  UIUtils.SetCaption(Label_DM, 'DEATHMATCH');

    if (Array_Games[id][7] = 'ZDOOM') then
    DoomDM_Global:=' -deathmatch -nomonsters ';

    if (id = 8) and (check_cliente.Checked = False) then
    MostrarQuakeServer(True);

  end
  else
  begin
  UIUtils.SetCaption(Label_DM, Lang_DGL(21));

    if (Array_Games[id][7] = 'ZDOOM') then
    DoomDM_Global:='';

    if (id = 8) then
    begin
    RxQuakeServer.State:=tssOff;
    //--------------------------------------------
    UIUtils.SetEnabled(Label_Opcoes, True);
    UIUtils.SetEnabled(RxOpcoes    , True);
    //--------------------------------------------
    MostrarLogo('08');
    UIUtils.SetVisible(combo_color, True);
    //--------------------------------------------
    MostrarQuakeServer(False);
    end;

  end;

ActiveControl:=Nil;
end;

procedure TForm1_DGL.RxOpcoesClick(Sender: TObject);
begin
BeginUIUpdate(Self);
Try
//----------------------------------------------------------

  if RxOpcoes.State = tssOn then
  begin
  Application.CreateForm(TForm3_NameFun, Form3_NameFun);
  Form3_NameFun.ShowModal;
  Form3_NameFun.Free;
  end
  else
  begin
  UIUtils.SetEnabled(label_name , True);
  UIUtils.SetEnabled(player_name, True);
  CoolStuff_Global:='+name '+Trim(player_name.Text);
  end;

ActiveControl:=Nil;

//----------------
Finally
EndUIUpdate(Self);
end;
//----------------
end;

procedure TForm1_DGL.RxBrutalClick(Sender: TObject);
var
Nome:String;
begin
  if RxBrutal.State = tssOn then
  begin
  Nome:=LowerCase(ExtractFileName(LoadingMod.FileName));
  LoadingMod.FileName:='';
  LoadingMod.InitialDir:=Caminho_Global;

    if LoadingMod.Execute then
    DoomMod_Global:=LoadingMod.FileName;

    if BlockIWAD(LoadingMod.FileName,True) or BlockIWAD(LoadingMod.FileName,False) then
    begin
    LoadingMod.FileName:='';
    RxBrutal.State := tssOff;
    MessageBox(Application.Handle,PChar(Lang_DGL(32)),PChar(Application.Title),MB_ICONERROR+MB_OK);
    end
    else
    begin
      if Length(LoadingMod.FileName) > 0 then
      RxBrutal.State := tssOn
      else
      RxBrutal.State := tssOff;
    end;

  end
  else
  begin
  DoomMod_Global:='';
  LoadingMod.FileName:='';
  end;

ActiveControl:=Nil;
end;

procedure TForm1_DGL.RxControleClick(Sender: TObject);
begin

  if RxControle.State = tssOn then
  begin
    {BLOOD + DUKE NUKEM 3D + SHADOW WARRIOR}
    if (id = 1) or (id = 5) or (id = 10) then
    MostrarSensibilidade(True);

  UIUtils.SetCaption(Label_Controle, 'MOUSE');
  end
  else
  begin
  MostrarSensibilidade(False);
  UIUtils.SetCaption(Label_Controle, Lang_DGL(18));
  end;

ActiveControl:=Nil;
end;

procedure TForm1_DGL.FormDblClick(Sender: TObject);
begin
Form1_DGL.ClientHeight:=MulDiv(461, CurrentPPI, 96);
Form1_DGL.ClientWidth :=MulDiv(633, CurrentPPI, 96);
end;

procedure TForm1_DGL.Menu_FirewallClick(Sender: TObject);
begin

  try
  FirewallBatch;
  finally
  MessageBox(Application.Handle,pchar(Language.Lang_DGL(17)),pchar(Application.Title),MB_ICONINFORMATION+MB_OK);
  end;

end;

procedure TForm1_DGL.Menu_SiteClick(Sender: TObject);
begin
ShellExecute(Handle,'open','http://phobosfreeware.blogspot.com','','',1);
end;

procedure TForm1_DGL.popup_pastaClick(Sender: TObject);
begin
ShellExecute(Application.Handle,'open',pchar(Caminho_Global),nil,nil,SW_SHOWNORMAL);
end;

procedure TForm1_DGL.config_menuClick(Sender: TObject);
var
Caminho_Conf:String;
begin

  if (id = 8) then
  Caminho_Conf:=ExtractFilePath(Application.ExeName)+Array_Games[id][3]+'id1/'+Array_Games[id][6]
  else
  Caminho_Conf:=ExtractFilePath(Application.ExeName)+Array_Games[id][3]+Array_Games[id][6];

ShellExecute(Handle, 'open', PChar(Caminho_Conf), nil, nil, SW_SHOWNORMAL);
end;

procedure TForm1_DGL.FormCreate(Sender: TObject);
begin
{BOTÃO STEAM - 03/03}
btn_start := TBotaoSteam.Create(Self);
btn_start.Parent := Self;
btn_start.SetBounds(MulDiv(215, CurrentPPI, 96), MulDiv(390, CurrentPPI, 96),
                    MulDiv(185, CurrentPPI, 96), MulDiv(32, CurrentPPI, 96));
btn_start.Enabled := False;
btn_start.OnClick := btn_startClick;
OnCloseQuery := ConfirmaFechar;
CarregarVersoes;

Lang_DGL(0);
DoubleBuffered := True;
SetDoubleBufferedRecursive(Self);

{IP AUTOMATICO - 01/04}
IP_Interno_Global:=GetInternalIP;
IP_Externo_Global:='0.0.0.0';

TThread.CreateAnonymousThread(
  procedure
  var
  IP:String;
  begin
  IP:=GetExternalIP;

    TThread.Queue(nil,
      procedure
      begin
      IP_Externo_Global:=IP;
      end);
  end).Start;

  {LISTA DE JOGOS}
  lvJogos.OnSelectItem := lvJogosSelectItem;
  lvJogos.OnDrawItem := lvJogosDrawItem;
  lvJogos.OnDblClick := lvJogosDblClick;
  lvJogos.OnMouseDown := lvJogosMouseDown;

  // forca a lista a pedir novamente a altura da linha
  lvJogos.Height := lvJogos.Height - 1;
  lvJogos.Height := lvJogos.Height + 1;
end;

procedure TForm1_DGL.WMMeasureItem(var Msg: TWMMeasureItem);
begin
  inherited;
  // 102 = ODT_LISTVIEW: divide a altura da lista entre todos os jogos
  if Msg.MeasureItemStruct^.CtlType = 102 then
  begin
    Msg.MeasureItemStruct^.itemHeight := (lvJogos.Height - 6) div Length(Array_Games);
    Msg.Result := 1;
  end;
end;

procedure TForm1_DGL.lvJogosMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Item: TListItem;
  p: TPoint;
begin
  if Button <> mbRight then
    Exit;

  Item := lvJogos.GetItemAt(X, Y);
  if Item = nil then
    Exit;

  BeginUIUpdate(Self);
  try
    Item.Selected := True;   // dispara o lvJogosSelectItem
    Item.Focused := True;
    p := lvJogos.ClientToScreen(Point(X, Y));

    {QUAKE}
    case id of
    1,5,10: begin
            menu_linha.Visible  :=True;
            popup_commit.Visible:=True;
            popup_qsp.Visible   :=False;
            menu_linha2.Visible :=False;
            popup_qw.Visible    :=False;
            popup_sa.Visible    :=False;
            popup_de.Visible    :=False;
            end;
    8: begin
       menu_linha.Visible  :=True;
       popup_commit.Visible:=False;
       popup_qsp.Visible   :=FileExists(Caminho_Global+'quakespasm.exe');
       menu_linha2.Visible :=popup_qsp.Visible;
       popup_qw.Visible:=DirectoryExists(Caminho_Global+'qw\');
       popup_sa.Visible:=DirectoryExists(Caminho_Global+'hipnotic\');
       popup_de.Visible:=DirectoryExists(Caminho_Global+'rogue\');
       end;
    else
    begin
    menu_linha.Visible  :=False;
    popup_commit.Visible:=False;
    popup_qsp.Visible   :=False;
    menu_linha2.Visible :=False;
    popup_qw.Visible    :=False;
    popup_sa.Visible    :=False;
    popup_de.Visible    :=False;
    end;
    end;

  finally
    EndUIUpdate(Self);
  end;

  // o menu abre so depois que a tela foi liberada
  if JogoInstalado(id) then
    PopupMenu1.Popup(p.X, p.Y);
end;

procedure TForm1_DGL.popup_qwClick(Sender: TObject);
var
Caminho_Conf:String;
begin
Caminho_Conf:=ExtractFilePath(Application.ExeName)+Array_Games[id][3]+'qw\config.cfg';
ShellExecute(Handle, 'open', PChar(Caminho_Conf), nil, nil, SW_SHOWNORMAL);
end;

procedure TForm1_DGL.popup_saClick(Sender: TObject);
var
Caminho_Conf:String;
begin
Caminho_Conf:=ExtractFilePath(Application.ExeName)+Array_Games[id][3]+'hipnotic\config.cfg';
ShellExecute(Handle, 'open', PChar(Caminho_Conf), nil, nil, SW_SHOWNORMAL);
end;

procedure TForm1_DGL.popup_deClick(Sender: TObject);
var
Caminho_Conf:String;
begin
Caminho_Conf:=ExtractFilePath(Application.ExeName)+Array_Games[id][3]+'rogue\config.cfg';
ShellExecute(Handle, 'open', PChar(Caminho_Conf), nil, nil, SW_SHOWNORMAL);
end;

procedure TForm1_DGL.popup_commitClick(Sender: TObject);
var
Caminho_Conf:String;
begin
Caminho_Conf:=ExtractFilePath(Application.ExeName)+Array_Games[id][3]+'COMMIT.dat';
ShellExecute(Handle, 'open', PChar(Caminho_Conf), nil, nil, SW_SHOWNORMAL);
end;

procedure TForm1_DGL.abfIntegerEdit1Enter(Sender: TObject);
begin
ActiveControl:=Nil;
end;

procedure TForm1_DGL.combo_colorDrawItem(Control: TWinControl;
  Index: Integer; Rect: TRect; State: TOwnerDrawState);
begin

  //----------------------------------
  {ZDOOM - CORES DO COMBOBOX}
  //----------------------------------
  with Control as TComboBox, Canvas do
  begin
    if (Index >= 0) and (Index < Items.Count) then
    begin
      try
      Brush.Color := StrToInt(Items[Index]);
      except
      Brush.Color := clBlack;
      end;
    end
  else
  Brush.Color := clBlack;
  FillRect(Rect);
  InflateRect(Rect, -2, -2);
  FillRect(Rect);
  end;
  //----------------------------------

end;

procedure TForm1_DGL.combo_colorChange(Sender: TObject);
begin
lvJogos.SetFocus;
end;

procedure TForm1_DGL.combo_doomChange(Sender: TObject);
begin

  {SKIN - DOOM e DOOM II}
  case combo_doom.ItemIndex of
  0: begin
     UIUtils.SetEnabled(combo_color, True);
     combo_color.ItemIndex:=0;
     combo_color.Items.Delete(8);
     end;
  1: begin
     UIUtils.SetEnabled(combo_color, False);
     combo_color.Items.Add(IntToStr($000167E5));
     combo_color.ItemIndex:=8;
     end;
  end;

lvJogos.SetFocus;
end;

procedure TForm1_DGL.ip_localKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if (check_cliente.Checked = True) then
  begin
    if Key = VK_RETURN then
    Refresh_Lan.OnClick(Sender);
  end;
end;

procedure TForm1_DGL.ip_localKeyPress(Sender: TObject; var Key: Char);
begin
 //----------------------------------
 if (key in [#32]) then
 key:=#0;
 //----------------------------------
end;

procedure TForm1_DGL.ip_localKeyUp(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin

  if (check_cliente.Checked = True) and (Key <> VK_RETURN) then
  begin
    //--------------------------------
    {DEBUG MODE}
    //--------------------------------
    if menu_debug.Checked = False then
    begin
    StatusBar1.Panels[1].Text:='';
    IMG_STATUS.Picture:=Nil;
    end;
    //--------------------------------

  UIUtils.SetEnabled(btn_start, False);

    if (Length(Trim(ip_local.Text)) = 0) or (Copy(ip_local.Text,1,1) = '0') then
    UIUtils.SetEnabled(Refresh_Lan, False)
    else
    UIUtils.SetEnabled(Refresh_Lan, True);
  end;

end;

procedure TForm1_DGL.abfIntegerEdit1Change(Sender: TObject);
begin

 if (Length(Trim(ip_porta.Text)) = 0) and (ip_porta.Focused = True)
 or (Trim(ip_porta.Text) = '0') then
 begin
   {QUANDO O FOCO ESTIVER NO CAMPO}
   if ActiveControl = ip_porta then
   begin
   //----------------------------------------
   {PORTAS DE REDE DEFAULT}
   //----------------------------------------
   SetEditText(ip_local, Array_Games[id][8]);
   ip_porta.SelectAll;
   //----------------------------------------
   end;
 end;
 
end;

procedure TForm1_DGL.abfIntegerEdit1KeyPress(Sender: TObject;
  var Key: Char);
begin
  //--------------------------------
  if not (key in ['0'..'9',#8]) then
  key:=#0;
  //--------------------------------
end;

procedure TForm1_DGL.abfIntegerEdit1KeyUp(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin

  if (check_cliente.Checked = True) and (Key <> VK_RETURN) then
  begin
    //--------------------------------
    {DEBUG MODE}
    //--------------------------------
    if menu_debug.Checked = False then
    begin
    StatusBar1.Panels[1].Text:='';
    IMG_STATUS.Picture:=Nil;
    end;
    //--------------------------------

  UIUtils.SetEnabled(btn_start, False);

    if (Length(Trim(ip_local.Text)) = 0) or (Copy(ip_porta.Text,1,1) = '0') then
    UIUtils.SetEnabled(Refresh_Lan, False)
    else
    UIUtils.SetEnabled(Refresh_Lan, True);
  end;

end;

procedure TForm1_DGL.check_singleClick(Sender: TObject);
begin
//------------------------------------------------------
Funcao_Config_Opcoes;
//------------------------------------------------------
end;

procedure TForm1_DGL.check_servidorClick(Sender: TObject);
begin
//------------------------------------------------------
Funcao_Config_Opcoes;
//------------------------------------------------------
end;

procedure TForm1_DGL.RadioButton3Click(Sender: TObject);
begin
//------------------------------------------------------
Funcao_Config_Opcoes;
//------------------------------------------------------
end;

procedure TForm1_DGL.player_nameChange(Sender: TObject);
begin

 if Length(player_name.Text) = 0 then
 begin
 UIUtils.SetEditText(player_name, UsuarioLogado);
 player_name.SelectAll;
 end;

end;

procedure TForm1_DGL.btn_startClick(Sender: TObject);
begin
  if Instalando then
  Exit;

  if btn_start.Estilo <> esJogar then
  begin
  IniciarInstalacao(id);
  Exit;
  end;

Config_Game_Global:=Caminho_Global+Array_Games[id][6];
VarParametro_Global:='';
Fecha_ESC:=False;

  if (player_name.Enabled = True) and (Length(Trim(player_name.Text)) = 0) then
  begin
  MessageBox(Application.Handle,pchar(Lang_DGL(1)),pchar(Application.Title),MB_ICONWARNING+MB_OK);
  player_name.SetFocus;
  Exit;
  end;

  //---------------------------------
  {SINGLE PLAYER OU MULTIPLAYER}
  //---------------------------------
  if check_single.Checked = True then
  Game_EXE_Global:=Array_Games[id][5]
  else
  Game_EXE_Global:=Array_Games[id][4];
  //---------------------------------

  //--------------------------------------------------------
  // CLIENTE - CONTAGEM PRA INICIAR
  //--------------------------------------------------------
  if check_cliente.Checked and (not menu_debug.Checked) then
  Contagem_Iniciar;
  //--------------------------------------------------------

{ARQUIVO DE CONFIGURAÇÃO DE CADA JOGO}
case id of

   {BLOOD - DUKE NUKEM - SHADOW WARRIOR} 
   1,5,10: DOSBOX_Bind_FPS_Games(Handle,DosBox_EXE_Global,Caminho_Global,Game_EXE_Global,menu_debug.Checked,RxControle.State = tssOn,check_single.Checked,check_servidor.Checked,check_cliente.Checked,ip_porta.Text,ip_local.Text,cont_player.Text,player_name.Text,Mouse_Global);

   {QUAKE}
   8: QUAKE_Bind_Spasm(id,RxDM.State = tssOn,RxQuakeServer.State = tssOn);

   {CONSTRUCTOR - RISE OF THE TRIAD - WARCRAFT II}
   2,9,11: DOSBOX_Bind_NEWS(Handle,DosBox_EXE_Global,Caminho_Global,Game_EXE_Global,menu_debug.Checked,check_single.Checked,check_servidor.Checked,check_cliente.Checked,ip_porta.Text,ip_local.Text,cont_player.Text,player_name.Text);

   {DOOM - DOOM II - HERETIC - HEXEN - WOLFENSTEIN 3D}
   3,4,6,7,12:
   begin
   Map_Global:='';
   ConfigureZDoom( id,RxControle.State = tssOn,menu_debug.Checked,player_name.Text,
                Config_Game_Global,Array_Games[id][4],
                GetZDoomMode(check_single.Checked,check_servidor.Checked),
                Map_Global,StrToIntDef(cont_player.Text,2),
                ip_porta.Text, ip_local.Text,
                combo_doom.ItemIndex,combo_color.ItemIndex,Screen.Width,Screen.Height,
                ResolveDebugPlayersUI,SelectMapUI
              );
   end;

end;

  //---------------
  if Fecha_ESC then
  Exit;
  //---------------

//----------------------------------------------------------
BeginUIUpdate(Self);
try
//----------------------------------------------------------

  //------------------------------------------
  // FINALIZAÇÃO DO START
  //------------------------------------------
  Config_Tela(False);
  //------------------------------------------
  btn_start.Caption:=Lang_DGL(5);
  Timer_MonitoraAPP.Enabled:=True;
  //------------------------------------------

//----------------------------------------------------------
Finally
EndUIUpdate(Self);
end;
//----------------------------------------------------------
end;

procedure TForm1_DGL.Refresh_LanClick(Sender: TObject);
begin
//-----------------------------------------------------------------------------

 //------------------------------------------
 {CASO ESTEJA SELECIONADO O CAMPO "SERVIDOR"}
 //------------------------------------------
 if check_servidor.Checked then
 UIUtils.SetEditText(ip_local, GetInternalIP);

 //------------------------------------------
 {CASO ESTEJA SELECIONADO O CAMPO "CLIENTE"}
 //------------------------------------------
 if check_cliente.Checked then
 begin

   if AguardandoConexao(Trim(ip_local.Text),StrToInt(ip_porta.Text),300) then
   begin
   MessageBox(Application.Handle,pchar(Lang_DGL(11)+' '+ip_local.Text+' ONLINE!'),pchar(Application.Title),MB_ICONINFORMATION+MB_OK);

   //-----------------------------------------------------------------------------
   Arquivo_INI.WriteString('DOS',  'IP_CLIENT',Trim(ip_local.Text));
   Arquivo_INI.WriteString('DOS','PORT_CLIENT_'+Array_Games[id][7],ip_porta.Text);
   //-----------------------------------------------------------------------------

     //--------------------------------
     {DEBUG MODE}
     //--------------------------------
     if menu_debug.Checked = False then
     begin
     StatusBar1.Panels[1].Text:='Online - '+Lang_DGL(12)+' '+ip_porta.Text;
     Form1_DGL.IMG_STATUS.Picture:=Nil;
     MostrarStatus(1);
     end;
     //--------------------------------

   UIUtils.SetEnabled(btn_start, True);
   end
   else
   begin
   MessageBox(Application.Handle,pchar(Lang_DGL(11)+' '+ip_local.Text+' OFFLINE!'),pchar(Application.Title),MB_ICONERROR+MB_OK);

     //--------------------------------
     {DEBUG MODE}
     //--------------------------------
     if menu_debug.Checked = False then
     begin
     StatusBar1.Panels[1].Text:='Offline - '+Lang_DGL(12)+' '+ip_porta.Text;
     Form1_DGL.IMG_STATUS.Picture:=Nil;
     MostrarStatus(0);
     end;
     //--------------------------------

   UIUtils.SetEnabled(btn_start, False);
   end;

end;
//-----------------------------------------------------------------------------
end;

procedure TForm1_DGL.Refresh_InternetClick(Sender: TObject);
begin
//----------------------------------------------
UIUtils.SetEditText(ip_internet, GetExternalIP);
//----------------------------------------------
end;

procedure TForm1_DGL.RxSenseClick(Sender: TObject);
begin

  if RxSense.State = tssOn then
  begin
  Application.CreateForm(TForm6_Mouse, Form6_Mouse);
  Form6_Mouse.ShowModal;
  Form6_Mouse.Free;
  end;

ActiveControl:=Nil;
end;

procedure TForm1_DGL.popup_qspClick(Sender: TObject);
begin
ShellExecute(Handle,'open','https://quakespasm.sourceforge.net/','','',1);
end;

procedure TForm1_DGL.Idioma_AutoClick(Sender: TObject);
begin
Lang_Apply(0);
end;

procedure TForm1_DGL.Idioma_PorClick(Sender: TObject);
begin
Lang_Apply(1);
end;

procedure TForm1_DGL.Idioma_EngClick(Sender: TObject);
begin
Lang_Apply(2);
end;

procedure TForm1_DGL.ConfirmaFechar(Sender: TObject; var CanClose: Boolean);
begin
CanClose:=not Instalando;

  if Instalando and (MessageBox(Handle,PChar(Lang_DGL(58)),PChar(Application.Title),MB_ICONQUESTION+MB_YESNO) = IDYES) then
  CancelarInstalacao(True);
end;

end.
