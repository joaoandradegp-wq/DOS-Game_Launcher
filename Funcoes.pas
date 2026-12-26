unit Funcoes;

interface

uses
  IdHTTP, System.IOUtils, SysUtils, Forms, Classes, Windows, ShellApi,
  Graphics, StdCtrls, WinSock, TlHelp32, IdIcmpClient, Messages,
  IniFiles, Buttons, MMSystem, Vcl.Controls, Vcl.WinXCtrls,
  //------------------------------------------------------------------
  Unit1, QUAKE_NameFun, MAP_Select, Language;

type
  TEstadoPortaUDP = (epuOnline, epuFechada, epuIndefinido);

  TFundoPos = record
    Nome: string;
    L, T, W, H: Integer;
  end;

{
const
  Fundos_Pos: array[0..12] of TFundoPos = (
    (Nome:'default'; L:400; T:280; W:256; H:256),
    (Nome:'01';      L:350; T:0;   W:420; H:420),
    (Nome:'02';      L:336; T:80;  W:561; H:320),
    (Nome:'03-04';   L:250; T:7;   W:739; H:338),
    (Nome:'04-04';   L:250; T:7;   W:739; H:338),
    (Nome:'05';      L:400; T:50;  W:354; H:360),
    (Nome:'06';      L:430; T:-10; W:261; H:390),
    (Nome:'07';      L:385; T:13;  W:320; H:325),
    (Nome:'08';      L:420; T:30;  W:287; H:390),
    (Nome:'09';      L:420; T:10;  W:269; H:320),
    (Nome:'10';      L:370; T:0;   W:340; H:347),
    (Nome:'11';      L:400; T:0;   W:330; H:380),
    (Nome:'12';      L:440; T:0;   W:269; H:340)
  );
}
const
  Fundos_Pos: array[0..13] of TFundoPos = (
    (Nome:'default'; L:400; T:260; W:256; H:256),
    {PHOBOS MODE - 01/01}
    (Nome:'phobos';  L:400; T:240; W:256; H:256),
    (Nome:'01';      L:350; T:10;  W:420; H:420),
    (Nome:'02';      L:302; T:72;  W:617; H:352),
    (Nome:'03-04';   L:220; T:6;   W:813; H:372),
    (Nome:'04-04';   L:220; T:6;   W:813; H:372),
    (Nome:'05';      L:370; T:20;  W:389; H:396),
    (Nome:'06';      L:410; T:-9;  W:287; H:429),
    (Nome:'07';      L:380; T:12;  W:352; H:358),
    (Nome:'08';      L:378; T:10;  W:316; H:429),
    (Nome:'09';      L:378; T:9;   W:296; H:352),
    (Nome:'10';      L:333; T:0;   W:374; H:382),
    (Nome:'11';      L:360; T:0;   W:363; H:418),
    (Nome:'12';      L:396; T:0;   W:296; H:374)
  );

const
  Marcas: array[1..12] of string = (
    '01',    // 01 Blood
    '02',    // 02 Constructor
    '03-04', // 03 Doom
    '03-04', // 04 Doom II
    '05',    // 05 Duke Nukem 3D
    '06',    // 06 Heretic
    '07',    // 07 Hexen
    '08',    // 08 Quake
    '09',    // 09 Rise of the Triad
    '10',    // 10 Shadow Warrior
    '11',    // 11 Warcraft II
    '12');   // 12 Wolfenstein 3D

//----------------------------------------------------------------------
procedure MostrarLogo(const Nome: string);
procedure MostrarFundo(const Nome: string);
procedure MostrarStatus(const Indice: Integer);
procedure PreRenderizarImagens;
//----------------------------------------------------------------------
procedure ResetarBotoes;
procedure ResetarBotoesInterno;
//----------------------------------------------------------------------
{NO_DOSBOX_Bind e DOSBOX_Bind_FPS}
//----------------------------------------------------------------------
procedure RunDOSBox(HandleApp: HWND; DosBox_EXE_Global, Arq_DosBox: string);
procedure ReplaceLinePrefix(L: TStringList; const Prefix, NewValue: string);
//----------------------------------------------------------------------
{NO_DOSBOX_Bind}
//----------------------------------------------------------------------
function WaitForWindowLike(const WindowText: string; Timeout: Integer): HWND;
procedure SendKey(Key: Word);
procedure SendChar(C: Char);
//----------------------------------------------------------------------
function GetInternalIP: String;
function GetExternalIP: String;
//----------------------------------------------------------------------
function VerificaUDPGenerico(const Host: string; Porta: Integer;
  const Payload: AnsiString; TimeoutMS: Integer = 500): TEstadoPortaUDP;
function AguardandoConexao(const Host: string; Porta: Integer;
  TimeoutMS: Integer = 500): Boolean;
//----------------------------------------------------------------------
procedure VarGlobais(Executavel,Diretorio,Versao,Blog:String);
function  ProcessExists(exeFileName: String): Boolean;
function  UsuarioLogado:String;
function  AspectRatio(Largura,Altura:Integer):Integer;
procedure FirewallBatch;
procedure Carrega_PCX(const FileName: String);
procedure Fecha_EXE(Executavel:String);
function  AppAberto(const NomeExe: string): Boolean;
//----------------------------------------------------------------------
function  ExtractNamePath(path: String):String;
function  ExtractName(const Filename:String):String;
function  ExtrairNumeroEntreAspas(const Linha: string; out Numero: Integer): Boolean;
procedure Copia_Pasta(Origem,Destino:String);
//----------------------------------------------------------------------
procedure Contagem_Iniciar;
procedure Seleciona_Fases;
procedure Funcao_Config_Opcoes;
function  Episodio_Numero(Episodio:String):Integer;
function  Listar_Arquivos(Lista:TListBox;Caminho,Extensao:String):String;
procedure Deleta_Lixo(Pasta_Game,Single_EXE,Multi_EXE:String);
procedure Modo_Game(Tipo:Integer);
procedure Lista_Cores(Game:Integer);
function  Config_Tela(On_Off:Boolean):Boolean;
//----------------------------------------------------------------------
//----------------------------------------------------------------------

implementation

{IMAGENS EXTERNAS - 03/07}
uses DOSBOX_Bind_FPS, Quake_Bind, UIUtils, Imagens, Instalador;

var
FundoAtual_Local,LogoAtual_Local:String;

{CACHE IMAGENS FINAIS}
CacheFinal: TStringList = nil;

//----------------------------------------------------------------------
//----------------------------------------------------------------------
procedure MostrarStatus(const Indice: Integer);
var
W, H, LW, LH, SrcW, SrcH: Integer;
Bmp, Final: TBitmap;
begin

  if (Indice < 0) or (Indice >= Form1_DGL.ImageCollection3.Count) then
  begin
  Form1_DGL.IMG_STATUS.Picture:=Nil;
  Exit;
  end;

W:=Form1_DGL.IMG_STATUS.Width;
H:=Form1_DGL.IMG_STATUS.Height;

SrcW:=Form1_DGL.ImageCollection3.Images[Indice].SourceImages[0].Image.Width;
SrcH:=Form1_DGL.ImageCollection3.Images[Indice].SourceImages[0].Image.Height;

  if (W <= 0) or (H <= 0) or (SrcW <= 0) or (SrcH <= 0) then
  Exit;

  {MANTEM A PROPORCAO DO ICONE}
  if (W / H) > (SrcW / SrcH) then
  begin
  LH:=H;
  LW:=Round(H * SrcW / SrcH);
  end
  else
  begin
  LW:=W;
  LH:=Round(W * SrcH / SrcW);
  end;

Bmp:=Form1_DGL.ImageCollection3.GetBitmap(Indice,LW,LH);
  try
  Final:=TBitmap.Create;
    try
    Final.PixelFormat:=pf24bit;
    Final.SetSize(W,H);
    Final.Canvas.Brush.Color:=Form1_DGL.Panel_Status.Color;
    Final.Canvas.FillRect(Rect(0,0,W,H));

    Bmp.AlphaFormat:=afPremultiplied;
    Final.Canvas.Draw((W-LW) div 2,(H-LH) div 2,Bmp);

    with Form1_DGL.IMG_STATUS do
    begin
    AutoSize    :=False;
    Stretch     :=False;
    Proportional:=False;
    Center      :=False;
    Transparent :=False;
    Picture.Assign(Final);
    end;
    finally
    Final.Free;
    end;
  finally
  Bmp.Free;
  end;

end;
//----------------------------------------------------------------------
//----------------------------------------------------------------------
{IMAGENS EXTERNAS - 04/07}
function CacheGet(const Chave: string): TBitmap;
var
i: Integer;
begin
Result:=nil;

  if CacheFinal = nil then
  Exit;

i:=CacheFinal.IndexOf(Chave);

  if i >= 0 then
  Result:=TBitmap(CacheFinal.Objects[i]);
end;
//----------------------------------------------------------------------
procedure CachePut(const Chave: string; Bmp: TBitmap);
begin
  if CacheFinal = nil then
  begin
  CacheFinal:=TStringList.Create;
  CacheFinal.OwnsObjects:=True;
  CacheFinal.CaseSensitive:=False;
  end;

CacheFinal.AddObject(Chave, Bmp);
end;
//----------------------------------------------------------------------
procedure MostrarFundo(const Nome: string);
var
i, PPI: Integer;
Nm: string;
L, T, W, H: Integer;
Final: TBitmap;
Wic: TWICImage;
Chave: string;
Achou: Boolean;
begin

  // no Phobos mode o fundo fica sempre na lua
  if Phobos_Ativo and (not SameText(Nome, 'phobos')) then
    Exit;
Nm := Nome;

  // Quake servidor usa a mesma posição do Quake
  if SameText(Nm, '08S') then
  Nm := '08';

// posição e tamanho originais do DFM (escalados pelo DPI atual)
PPI := Form1_DGL.CurrentPPI;
Achou := False;
L := 0; T := 0; W := 0; H := 0;

  for i := Low(Fundos_Pos) to High(Fundos_Pos) do
    if SameText(Fundos_Pos[i].Nome, Nm) then
    begin
      L := MulDiv(Fundos_Pos[i].L, PPI, 96);
      T := MulDiv(Fundos_Pos[i].T, PPI, 96);
      W := MulDiv(Fundos_Pos[i].W, PPI, 96);
      H := MulDiv(Fundos_Pos[i].H, PPI, 96);
      Achou := True;
      Break;
    end;

  if not Achou then
  Exit;

Wic := ObterFundo(Nome);   // do cache: NÃO liberar

  if Wic = nil then
  Exit;

Chave := 'F|' + Nome + '|' + IntToStr(W) + 'x' + IntToStr(H);
Final := CacheGet(Chave);

  if Final = nil then
  begin
  Final := TBitmap.Create;
  Final.PixelFormat := pf24bit;
  Final.SetSize(W, H);
  Final.Canvas.Brush.Color := Form1_DGL.Color;
  Final.Canvas.FillRect(Rect(0, 0, W, H));
  Final.Canvas.StretchDraw(Rect(0, 0, W, H), Wic);
  CachePut(Chave, Final);   // o cache passa a ser dono: NAO liberar
  end;

  with Form1_DGL.img_fundo do
  begin
  AutoSize     := False;
  Stretch      := True;
  Proportional := False;
  Transparent  := False;

  Visible := False;
  SetBounds(L, T, W, H);
  Picture.Assign(Final);
  SendToBack;
  Visible := True;
  end;

end;
//----------------------------------------------------------------------
//----------------------------------------------------------------------
{IMAGENS EXTERNAS - 05/07}
procedure MostrarLogo(const Nome: string);
var
W, H, LW, LH, SrcW, SrcH: Integer;
Final: TBitmap;
Wic: TWICImage;
Chave: string;
begin

  // no Phobos mode não mostra capa, só o gif_dos
  if Phobos_Ativo then
  begin
    Form1_DGL.img_game.Picture := nil;
    UIUtils.SetVisible(Form1_DGL.img_game, False);
    UIUtils.SetVisible(Form1_DGL.gif_dos, True);
    Exit;
  end;

Wic:=ObterCapa(Nome);   // do cache: NÃO liberar

   if Wic = nil then
   begin
   Form1_DGL.img_game.Picture:=Nil;
   Exit;
   end;

W:=Form1_DGL.img_game.Width;
H:=Form1_DGL.img_game.Height;

SrcW:=Wic.Width;
SrcH:=Wic.Height;

   if (W <= 0) or (H <= 0) or (SrcW <= 0) or (SrcH <= 0) then
   Exit;

   if (W / H) > (SrcW / SrcH) then
   begin
   LH:=H;
   LW:=Round(H * SrcW / SrcH);
   end
   else
   begin
   LW:=W;
   LH:=Round(W * SrcH / SrcW);
   end;

Chave:='L|' + Nome + '|' + IntToStr(W) + 'x' + IntToStr(H);
Final:=CacheGet(Chave);

  if Final = nil then
  begin
  Final:=TBitmap.Create;
  Final.PixelFormat:=pf24bit;
  Final.SetSize(W,H);
  Final.Canvas.Brush.Color:=clBlack;
  Final.Canvas.FillRect(Rect(0,0,W,H));
  Final.Canvas.StretchDraw(Rect((W-LW) div 2,(H-LH) div 2,(W-LW) div 2+LW,(H-LH) div 2+LH),Wic);
  CachePut(Chave, Final);   // o cache passa a ser dono: NAO liberar
  end;

  with Form1_DGL.img_game do
  begin
  AutoSize    :=False;
  Stretch     :=False;
  Proportional:=False;
  Center      :=False;
  Transparent :=False;
  Picture.Assign(Final);
  end;

end;
//----------------------------------------------------------------------
//----------------------------------------------------------------------
procedure PreRenderizarImagens;
const
Variantes: array[0..8] of string =
  ('01A','01B','03A','03B','03W','05A','08S','10A','10B');
var
i: Integer;
begin
  for i:=1 to 12 do
  begin
  MostrarLogo (Array_Games[i][1]);
  MostrarFundo(Marcas[i]);
  Application.ProcessMessages;   // mantem a animacao da splash girando
  end;

  {LOGOS ALTERNATIVOS - DLC, SIGIL, QUAKE SERVER ETC.}
  for i:=Low(Variantes) to High(Variantes) do
  begin
  MostrarLogo(Variantes[i]);
  Application.ProcessMessages;
  end;

MostrarFundo('08S');
MostrarFundo('default');
Form1_DGL.img_game.Picture:=Nil;
end;

//----------------------------------------------------------------------
//----------------------------------------------------------------------
procedure ResetarBotoes;
begin
SendMessage(Form1_DGL.Handle, WM_SETREDRAW, 0, 0);
  try
  ResetarBotoesInterno;
  finally
  SendMessage(Form1_DGL.Handle, WM_SETREDRAW, 1, 0);
  Form1_DGL.Invalidate;
  end;
end;
//----------------------------------------------------------------------
//----------------------------------------------------------------------
procedure ResetarBotoesInterno;
var
i: Integer;
Botoes: array[0..5] of TControl;
Labels: array[0..5] of TLabel;
begin
//Form1_DGL.img_game.Picture:=Nil;

Botoes[0] := Form1_DGL.RxControle;
Botoes[1] := Form1_DGL.RxSense;
Botoes[2] := Form1_DGL.RxBrutal;
Botoes[3] := Form1_DGL.RxOpcoes;
Botoes[4] := Form1_DGL.RxDM;
Botoes[5] := Form1_DGL.RxQuakeServer;

Labels[0] := Form1_DGL.Label_Controle;
Labels[1] := Form1_DGL.Label_Sense;
Labels[2] := Form1_DGL.Label_Brutal;
Labels[3] := Form1_DGL.Label_Opcoes;
Labels[4] := Form1_DGL.Label_DM;
Labels[5] := Form1_DGL.Label_QuakeServer;

  for i := Low(Botoes) to High(Botoes) do
  begin
    if Assigned(Botoes[i]) then
    begin
      if Botoes[i] is TSpeedButton then
      begin
        if TSpeedButton(Botoes[i]).Down then
        TSpeedButton(Botoes[i]).Down := False;
      end
      else
      if Botoes[i] is TToggleSwitch then
      begin
        if TToggleSwitch(Botoes[i]).State = tssOn then
        TToggleSwitch(Botoes[i]).State := tssOff;
      end;
      //-----------------
      if not Botoes[i].Enabled then
      Botoes[i].Enabled := True;
      //-----------------
      if Botoes[i].Visible then
      Botoes[i].Visible := False;
    end;
  end;

  for i := Low(Labels) to High(Labels) do
  begin
    if Assigned(Labels[i]) then
    begin
      with Labels[i] do
      begin
        if not Enabled then
        Enabled := True;
        //-----------------
        if Visible then
        Visible := False;
      end;
    end;
  end;
  {COOPERATIVO/DEATHMATCH}
  Form1_DGL.Label_DM.Caption:=Lang_DGL(21);

end;
//----------------------------------------------------------------------
//----------------------------------------------------------------------
procedure FirewallBatch;
const
APP01='CONFIG\bin\DOSBox.exe';
APP02='CONFIG\bin\zdoom\zdoom.exe';
APP03='DOS\QUAKE\qwcl.exe';
APP04='DOS\QUAKE\qwsv.exe';
APP05='DOS\QUAKE\quakespasm.exe';
var
cmd,BasePath: String;
begin
BasePath:=ExtractFilePath(Application.ExeName);

cmd :=
    'netsh advfirewall firewall add rule name="DGL_'+ExtractFileName(APP01)+'" dir=in action=allow program="' + BasePath + APP01 + '" enable=yes && ' +
    'netsh advfirewall firewall add rule name="DGL_'+ExtractFileName(APP02)+'" dir=in action=allow program="' + BasePath + APP02 + '" enable=yes && ' +
    'netsh advfirewall firewall add rule name="DGL_'+ExtractFileName(APP03)+'" dir=in action=allow program="' + BasePath + APP03 + '" enable=yes && ' +
    'netsh advfirewall firewall add rule name="DGL_'+ExtractFileName(APP04)+'" dir=in action=allow program="' + BasePath + APP04 + '" enable=yes && ' +
    'netsh advfirewall firewall add rule name="DGL_'+ExtractFileName(APP05)+'" dir=in action=allow program="' + BasePath + APP05 + '" enable=yes';

ShellExecute(0, 'runas', 'cmd.exe', PChar('/c ' + Cmd), nil, SW_HIDE);
end;
//----------------------------------------------------------------------
//----------------------------------------------------------------------
procedure RunDOSBox(HandleApp: HWND; DosBox_EXE_Global, Arq_DosBox: string);
begin
ShellExecute(HandleApp,'open',PChar(DosBox_EXE_Global),PChar('-conf '+ExtractFileName(Arq_DosBox)),PChar(ExtractFilePath(Arq_DosBox)),SW_NORMAL);
end;
//----------------------------------------------------------------------
//----------------------------------------------------------------------
procedure ReplaceLinePrefix(L: TStringList; const Prefix, NewValue: string);
var i: Integer;
begin
  for i := 0 to L.Count-1 do
    if Pos(Prefix, L[i]) = 1 then
    L[i] := NewValue;
end;
//----------------------------------------------------------------------
//----------------------------------------------------------------------
procedure SendKey(Key: Word);
var
Input: TInput;
begin
ZeroMemory(@Input, SizeOf(Input));
Input.Itype := INPUT_KEYBOARD;
Input.ki.wVk := Key;
SendInput(1, Input, SizeOf(Input));

Sleep(30);

ZeroMemory(@Input, SizeOf(Input));
Input.Itype := INPUT_KEYBOARD;
Input.ki.wVk := Key;
Input.ki.dwFlags := KEYEVENTF_KEYUP;
SendInput(1, Input, SizeOf(Input));

end;
//----------------------------------------------------------------------
//----------------------------------------------------------------------
procedure SendChar(C: Char);
begin
SendKey(Ord(UpCase(C)));
end;
//----------------------------------------------------------------------
//----------------------------------------------------------------------
function WaitForWindowLike(const WindowText: string; Timeout: Integer): HWND;
var
Start: DWORD;
h: HWND;
Title: array[0..255] of Char;
begin
Start := GetTickCount;
Result := 0;

  repeat
  h := GetWindow(GetDesktopWindow, GW_CHILD);

    while h <> 0 do
    begin
    GetWindowText(h, Title, 255);

      if Pos(LowerCase(WindowText), LowerCase(Title)) > 0 then
      begin
      Result := h;
      Exit;
      end;

    h := GetWindow(h, GW_HWNDNEXT);
    end;

  Sleep(50);
  until GetTickCount - Start > DWORD(Timeout);

end;
//----------------------------------------------------------------------
//----------------------------------------------------------------------
function ExtrairNumeroEntreAspas(const Linha: string; out Numero: Integer): Boolean;
var
P1, P2: Integer;
S: string;
begin
Result := False;
P1 := Pos('"', Linha);

  if P1 = 0 then
  Exit;

P2 := Pos('"', Copy(Linha, P1 + 1, MaxInt));

  if P2 = 0 then
  Exit;

S := Copy(Linha, P1 + 1, P2 - 1);
Result := TryStrToInt(S, Numero);
end;
//----------------------------------------------------------------------
//----------------------------------------------------------------------
function PingIP(const Host: string; TimeoutMS: Integer = 500): Boolean;
var
  ICMP: TIdICMPClient;
begin
  Result := False;
  ICMP := TIdICMPClient.Create(nil);
  try
    ICMP.Host := Host;
    ICMP.ReceiveTimeout := TimeoutMS;
    try
      ICMP.Ping;
      Result := ICMP.ReplyStatus.BytesReceived > 0;
    except
      Result := False;
    end;
  finally
    ICMP.Free;
  end;
end;
//----------------------------------------------------------------------
//----------------------------------------------------------------------
function VerificaUDPGenerico(const Host: string; Porta: Integer;
  const Payload: AnsiString; TimeoutMS: Integer = 500): TEstadoPortaUDP;
var
  WSAData: TWSAData;
  Sock: TSocket;
  Addr, FromAddr: TSockAddrIn;
  HostEnt: PHostEnt;
  Mode: u_long;
  FDSet: TFDSet;
  TimeVal: TTimeVal;
  RecvBuf: array[0..1023] of Byte;
  BytesRecv, FromLen: Integer;
  SendData: AnsiString;
begin
  Result := epuIndefinido;

  if WSAStartup($0202, WSAData) <> 0 then
    Exit;
  try
    HostEnt := gethostbyname(PAnsiChar(AnsiString(Host)));
    if HostEnt = nil then Exit;

    FillChar(Addr, SizeOf(Addr), 0);
    Addr.sin_family := AF_INET;
    Addr.sin_port := htons(Porta);
    Addr.sin_addr.S_addr := PInAddr(HostEnt^.h_addr_list^)^.S_addr;

    Sock := socket(AF_INET, SOCK_DGRAM, IPPROTO_UDP);
    if Sock = INVALID_SOCKET then Exit;
    try
      Mode := 1;
      ioctlsocket(Sock, FIONBIO, Mode);

      if Payload = '' then
        SendData := #0
      else
        SendData := Payload;

      if sendto(Sock, SendData[1], Length(SendData), 0, Addr, SizeOf(Addr)) = SOCKET_ERROR then
        Exit;

      FD_ZERO(FDSet);
      FD_SET(Sock, FDSet);
      TimeVal.tv_sec := TimeoutMS div 1000;
      TimeVal.tv_usec := (TimeoutMS mod 1000) * 1000;

      if select(0, @FDSet, nil, nil, @TimeVal) > 0 then
      begin
        FromLen := SizeOf(FromAddr);
        BytesRecv := recvfrom(Sock, RecvBuf, SizeOf(RecvBuf), 0, FromAddr, FromLen);
        if BytesRecv > 0 then
          Result := epuOnline
        else if (WSAGetLastError = WSAECONNRESET) then
          Result := epuFechada;
      end;
    finally
      closesocket(Sock);
    end;
  finally
    WSACleanup;
  end;
end;

function AguardandoConexao(const Host: string; Porta: Integer;
  TimeoutMS: Integer = 500): Boolean;
begin
  Result := VerificaUDPGenerico(Host, Porta, '', TimeoutMS) <> epuFechada;
end;
//----------------------------------------------------------------------
//----------------------------------------------------------------------
procedure VarGlobais(Executavel,Diretorio,Versao,Blog:String);
begin
     DGL_EXE_Global:=Executavel;
    DGL_RAIZ_Global:=Diretorio;
  DGL_VERSAO_Global:=Versao;
    DGL_BLOG_Global:=Blog;
end;
//----------------------------------------------------------------------
//----------------------------------------------------------------------
function GetExternalIP: string;
var
  HTTP: TIdHTTP;
begin
  Result := '0.0.0.0';
  HTTP := TIdHTTP.Create(nil);
  try
    Result := Trim(HTTP.Get('http://api.ipify.org'));
    if Result = '' then
      Result := '0.0.0.0';
  except
    Result := '0.0.0.0';
  end;
  HTTP.Free;
end;
//----------------------------------------------------------------------
//----------------------------------------------------------------------
function GetInternalIP: string;
var
  WSAData: TWSAData;
  HostName: array[0..255] of AnsiChar;
  HostEnt: PHostEnt;
  Addr: PInAddr;
begin
  Result := '0.0.0.0';

  if WSAStartup($0202, WSAData) <> 0 then Exit;

  try
    if gethostname(HostName, SizeOf(HostName)) = SOCKET_ERROR then Exit;

    HostEnt := gethostbyname(HostName);
    if HostEnt = nil then Exit;

    Addr := PInAddr(HostEnt^.h_addr_list^);
    if Addr <> nil then
      Result := inet_ntoa(Addr^);
  finally
    WSACleanup;
  end;
end;
//------------------------------------------------------------------------------
//------------------------------------------------------------------------------
function ProcessExists(exeFileName: String):Boolean;
var
  ContinueLoop: BOOL;
  FSnapshotHandle: THandle;
  FProcessEntry32: TProcessEntry32;
begin
  FSnapshotHandle := CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0);
  FProcessEntry32.dwSize := SizeOf(FProcessEntry32);
  ContinueLoop := Process32First(FSnapshotHandle, FProcessEntry32);
  Result := False;
  while Integer(ContinueLoop) <> 0 do
  begin
    if ((UpperCase(ExtractFileName(FProcessEntry32.szExeFile)) =
      UpperCase(ExeFileName)) or (UpperCase(FProcessEntry32.szExeFile) =
      UpperCase(ExeFileName))) then
    begin
      Result := True;
    end;
    ContinueLoop := Process32Next(FSnapshotHandle, FProcessEntry32);
  end;
  CloseHandle(FSnapshotHandle);
end;
//------------------------------------------------------------------------------
//------------------------------------------------------------------------------
function Episodio_Numero(Episodio:String):Integer;
var
i:Integer;
begin

   for i:=1 to Length(Array_Episodios) do
   begin
     if Array_Episodios[i][3] = Episodio then
     Result:=StrToInt(Array_Episodios[i][2]);
   end;

end;
//------------------------------------------------------------------------------
//------------------------------------------------------------------------------
procedure Copia_Pasta(Origem,Destino:String);
var
dados:TSHFileOpStruct;
begin
FillChar(Dados,SizeOf(Dados), 0);
  with Dados do
  begin
  wFunc :=FO_COPY;
  pFrom :=PChar(Origem);
  pTo   :=PChar(Destino);
  fFlags:=FOF_ALLOWUNDO;
  end;
SHFileOperation(dados);
end;
//------------------------------------------------------------------------------
//------------------------------------------------------------------------------
function UsuarioLogado:String;
var
i:DWord;
user:String;
begin
i:=255;
SetLength(user,i);
Windows.GetUserName(PChar(user),i);
user:=String(PChar(user));
Result:=user;
end;
//------------------------------------------------------------------------------
//------------------------------------------------------------------------------
function AspectRatio(Largura,Altura:Integer):Integer;
var
aux:Double;
begin
aux:=Trunc((Largura/Altura)*100)/100;

 {4:3}
 if FloatToStr(aux) = '1,33' then
 Result:=3
 {16:9}
 else if FloatToStr(aux) = '1,77' then
 Result:=1
 {Autodetect}
 else
 Result:=0;

end;
//------------------------------------------------------------------------------
//------------------------------------------------------------------------------
procedure Centraliza_Janela(const Nome_WinSpy: string);
var
DOSBox,CLauncher:TRect;
DOSBox_X,DOSBox_Y,CLauncher_X,CLauncher_Y,X,Y:Integer;
DOSBox_Wnd:HWND;
begin
DOSBox_Wnd:=FindWindow(PChar(Nome_WinSpy),nil);

   if DOSBox_Wnd=0 then
   Exit; //DOSBOX AINDA NÃO ABRIU

GetWindowRect(DOSBox_Wnd,DOSBox);
GetWindowRect(Application.MainForm.Handle,CLauncher);

//DOSBOX - Largura e Altura
DOSBox_X:=DOSBox.Right -DOSBox.Left;
DOSBox_Y:=DOSBox.Bottom-DOSBox.Top;

//DOS GAME LAUNCHER - Largura e Altura
CLauncher_X:=CLauncher.Right -CLauncher.Left;
CLauncher_Y:=CLauncher.Bottom-CLauncher.Top;

X:=CLauncher.Left+((CLauncher_X div 2)-(DOSBox_X div 2));
Y:=CLauncher.Top +((CLauncher_Y div 2)-(DOSBox_Y div 2));

MoveWindow(DOSBox_Wnd,X,Y,DOSBox_X,DOSBox_Y,True);
end;
//------------------------------------------------------------------------------
//------------------------------------------------------------------------------
{$POINTERMATH ON}
function Ler_PCX(const FileName: string): TBitmap;
var
  Dados, Linha: TBytes;
  Pal: array[0..255, 0..2] of Byte;
  Pos, W, H, Planos, BytesLinha, x, y, k, Cont: Integer;
  Dado: Byte;
  Pix: PByte;
begin
  Dados := TFile.ReadAllBytes(FileName);

  if (Length(Dados) < 128) or (Dados[0] <> $0A) or (Dados[2] <> 1) then
    raise Exception.Create('Arquivo PCX inválido');

  Planos := Dados[65];
  if (Dados[3] <> 8) or not (Planos in [1, 3]) then
    raise Exception.Create('PCX não suportado (só 8 bits, com 1 ou 3 planos)');

  W := (Dados[8]  or (Dados[9]  shl 8)) - (Dados[4] or (Dados[5] shl 8)) + 1;
  H := (Dados[10] or (Dados[11] shl 8)) - (Dados[6] or (Dados[7] shl 8)) + 1;
  BytesLinha := Dados[66] or (Dados[67] shl 8);

  //Paleta de 256 cores: fica nos últimos 768 bytes, depois do marcador $0C
  if Planos = 1 then
  begin
    if (Length(Dados) < 128 + 769) or (Dados[Length(Dados) - 769] <> $0C) then
      raise Exception.Create('PCX sem paleta de 256 cores');
    for k := 0 to 255 do
    begin
      Pal[k, 0] := Dados[Length(Dados) - 768 + k * 3];     // R
      Pal[k, 1] := Dados[Length(Dados) - 768 + k * 3 + 1]; // G
      Pal[k, 2] := Dados[Length(Dados) - 768 + k * 3 + 2]; // B
    end;
  end;

  Pos := 128;
  SetLength(Linha, BytesLinha * Planos);
  Result := TBitmap.Create;
  try
    Result.PixelFormat := pf24bit;
    Result.SetSize(W, H);

    for y := 0 to H - 1 do
    begin
      //Descompacta uma linha (RLE)
      k := 0;
      while k < Length(Linha) do
      begin
        if Pos >= Length(Dados) then
          raise Exception.Create('PCX incompleto');
        Dado := Dados[Pos]; Inc(Pos);
        Cont := 1;
        if (Dado and $C0) = $C0 then
        begin
          Cont := Dado and $3F;
          if Pos >= Length(Dados) then
            raise Exception.Create('PCX incompleto');
          Dado := Dados[Pos]; Inc(Pos);
        end;
        while (Cont > 0) and (k < Length(Linha)) do
        begin
          Linha[k] := Dado; Inc(k); Dec(Cont);
        end;
      end;

      //Converte a linha para 24 bits (ordem BGR do Windows)
      Pix := Result.ScanLine[y];
      for x := 0 to W - 1 do
      begin
        if Planos = 1 then
        begin
          Pix[0] := Pal[Linha[x], 2];
          Pix[1] := Pal[Linha[x], 1];
          Pix[2] := Pal[Linha[x], 0];
        end
        else
        begin
          Pix[0] := Linha[x + 2 * BytesLinha];
          Pix[1] := Linha[x + BytesLinha];
          Pix[2] := Linha[x];
        end;
        Inc(Pix, 3);
      end;
    end;
  except
    Result.Free;
    raise;
  end;
end;
{$POINTERMATH OFF}
//------------------------------------------------------------------------------
procedure Carrega_PCX(const FileName: string);
var
  Bmp: TBitmap;
begin
  if SameText(ExtractFileExt(FileName), '.pcx') then
  begin
    Bmp := Ler_PCX(FileName);
    try
      Form3_NameFun.Image1.Picture.Bitmap.Assign(Bmp);
    finally
      Bmp.Free;
    end;
  end
  else
    Form3_NameFun.Image1.Picture.LoadFromFile(FileName); // BMP, PNG, JPG, GIF
end;
//------------------------------------------------------------------------------
//------------------------------------------------------------------------------
procedure Fecha_EXE(Executavel:String);
var
Janela:THandle;
begin
Janela:=FindWindow(nil,pchar(Executavel));
 if Janela > 0 then
 SendMessage(Janela,$0010,0,0);
end;
//------------------------------------------------------------------------------
//------------------------------------------------------------------------------
procedure Seleciona_Fases;
begin
Application.CreateForm(TForm4_Select, Form4_Select);
Form4_Select.ShowModal;
Form4_Select.Free;
end;
//------------------------------------------------------------------------------
//------------------------------------------------------------------------------
function Listar_Arquivos(Lista:TListBox;Caminho,Extensao:String):String;
var
SR:TSearchRec;
i:Integer;
begin
Lista.Clear;

 i:=FindFirst(Caminho+'*.'+Extensao,faAnyFile,SR);
 while i = 0 do
 begin
 Lista.Items.Add(ExtractName(SR.Name));
 i:=FindNext(SR);
 end;

end;
//------------------------------------------------------------------------------
//------------------------------------------------------------------------------
procedure Contagem_Iniciar;
var
contador:Integer;
begin
contador:=6;

Form1_DGL.btn_start.Enabled:=False;

 while contador > 1 do
 begin
 Dec(contador);
 Form1_DGL.btn_start.Caption:=Lang_DGL(14)+' ('+inttostr(contador)+')';
 Form1_DGL.btn_start.Refresh;
 PlaySound(PChar(ExtractFilePath(Application.ExeName)+'CONFIG\bin\st_button.wav'),0,SND_FILENAME or SND_ASYNC);
 Sleep(1000);
 end;

end;
//------------------------------------------------------------------------------
//{BOTOES DPI - 01/07}
//------------------------------------------------------------------------------
function PassoBotao: Integer;
begin
Result:=MulDiv(24, Form1_DGL.CurrentPPI, 96);
end;
//------------------------------------------------------------------------------
//------------------------------------------------------------------------------
procedure Modo_Game(Tipo:Integer);
var
Caminho_INI:String;
Arquivo_INI:TIniFile;
begin
Caminho_INI:=ExtractFilePath(Application.ExeName)+'dos.ini';
CoolStuff_Global:='';

 case Tipo of
  {SINGLE PLAYER}
  0: begin
     SetGlyph(Form1_DGL.Refresh_Lan, Form1_DGL.VirtualImageList3, 4);
     //--------------------------------------------
     SetEnabled(Form1_DGL.label_name , False);
     SetEnabled(Form1_DGL.player_name, False);
     SetEnabled(Form1_DGL.cont_player, False);
     SetEnabled(Form1_DGL.cont_seta  , False);
     SetVisible(Form1_DGL.combo_color, False);
     SetVisible(Form1_DGL.combo_doom , False);
     //--------------------------------------------
     SetCaption (Form1_DGL.Label2     , 'LAN:');
     SetEditText(Form1_DGL.ip_local   , '0.0.0.0');
     SetEditText(Form1_DGL.ip_internet, '0.0.0.0');
     SetEditText(Form1_DGL.ip_porta   , '0');
     SetEnabled (Form1_DGL.ip_local   , False);
     SetEnabled (Form1_DGL.ip_internet, False);
     SetEnabled (Form1_DGL.ip_porta   , False);
     //--------------------------------------------
     SetEnabled(Form1_DGL.Refresh_Lan     , False);
     SetEnabled(Form1_DGL.Refresh_Internet, False);
     //--------------------------------------------
     SetEnabled(Form1_DGL.Label1, False);
     SetEnabled(Form1_DGL.Label2, False);
     SetEnabled(Form1_DGL.Label3, False);
     //--------------------------------------------
     SetEnabled(Form1_DGL.btn_start, True);
     Form1_DGL.lvJogos.SetFocus;
     //--------------------------------------------
     end;
  {SERVIDOR}
  1: begin
     SetEnabled(Form1_DGL.player_name, True);
     SetGlyph(Form1_DGL.Refresh_Lan  , Form1_DGL.VirtualImageList3, 4);
     //---------------------------------------------------------
     Form1_DGL.player_name.SetFocus;
     //---------------------------------------------------------
     SetCaption (Form1_DGL.Label2     , 'LAN:');
     Form1_DGL.ip_local.ReadOnly:=True;
     Form1_DGL.ip_porta.ReadOnly:=True;
     SetEditText(Form1_DGL.ip_local   , IP_Interno_Global);
     SetEnabled (Form1_DGL.ip_local   , True);
     SetEditText(Form1_DGL.ip_internet, IP_Externo_Global);
     SetEnabled (Form1_DGL.ip_internet, True);
     SetEnabled (Form1_DGL.ip_porta   , True);
     //------------------------------------------------------------------------------------------
     Arquivo_INI:=TIniFile.Create(Caminho_INI);
     SetEditText(Form1_DGL.ip_porta,Arquivo_INI.ReadString('DOS','PORT_SERVER_'+Array_Games[id][7],''));
     Arquivo_INI.Free;
     //------------------------------------------------------------------------------------------
       if Length(Form1_DGL.ip_porta.Text) = 0 then
       SetEditText(Form1_DGL.ip_porta, Array_Games[id][8]);
     //---------------------------------------------------------
     SetEnabled(Form1_DGL.Refresh_Lan     , True);
     SetEnabled(Form1_DGL.Refresh_Internet, True);
     //---------------------------------------------------------
     SetEnabled(Form1_DGL.Label1, True);
     SetEnabled(Form1_DGL.Label2, True);
     SetEnabled(Form1_DGL.Label3, True);
     //---------------------------------------------------------
     SetEnabled(Form1_DGL.btn_start, True);
     //---------------------------------------------------------
     end;
  {CLIENTE}
  2: begin
     SetGlyph(Form1_DGL.Refresh_Lan, Form1_DGL.VirtualImageList3, 5);
     //-----------------------------------------------
     SetCaption(Form1_DGL.Label2     , Lang_DGL(15)+':');
     Form1_DGL.ip_local.ReadOnly:=False;
     Form1_DGL.ip_porta.ReadOnly:=False;
     SetEnabled(Form1_DGL.ip_local   , True);
     SetEditText(Form1_DGL.ip_internet, IP_Externo_Global);
     SetEnabled(Form1_DGL.ip_internet, False);
     SetEnabled(Form1_DGL.ip_porta   , True);
     //------------------------------------------------------------------------------------------
     Arquivo_INI:=TIniFile.Create(Caminho_INI);
     SetEditText(Form1_DGL.ip_local,Arquivo_INI.ReadString('DOS',  'IP_CLIENT',''));
     SetEditText(Form1_DGL.ip_porta,Arquivo_INI.ReadString('DOS','PORT_CLIENT_'+Array_Games[id][7],''));
     Arquivo_INI.Free;
     //------------------------------------------------------------------------------------------
       if Length(Trim(Form1_DGL.ip_porta.Text)) = 0 then
       SetEditText(Form1_DGL.ip_porta, Array_Games[id][8]);
     //-----------------------------------------------
     SetEnabled(Form1_DGL.Refresh_Lan,Trim(Form1_DGL.ip_local.Text) <> '');
     SetEnabled(Form1_DGL.Refresh_Internet, False);
     //-----------------------------------------------
     SetEnabled(Form1_DGL.Label1, False);
     SetEnabled(Form1_DGL.Label2, True);
     SetEnabled(Form1_DGL.Label3, True);
     //-----------------------------------------------
     SetEnabled(Form1_DGL.btn_start, False);
     //-----------------------------------------------
     Form1_DGL.ip_local.SetFocus;
     Form1_DGL.ip_local.SelectAll;
     //-----------------------------------------------
     end;
  end;

  case id of
     {DOOM + DOOM II}
     3,4: begin
          MostrarOpcoes(False);
          MostrarQuakeServer(False);

            {SINGLE PLAYER E CLIENTE}
            if (Tipo = 0) or (Tipo = 2) then
            begin
            //------------------------------------------------------
            // {BOTOES DPI - 02/07}  (DOOM - SINGLE/CLIENTE)
            PosicionarBotao(Form1_DGL.RxBrutal,Form1_DGL.Label_Brutal,Form1_DGL.RxControle.Top + PassoBotao);
            Form1_DGL.RxBrutal.State:=tssOff;
            //------------------------------------------------------
            MostrarBrutal(True);
            MostrarDM(False);
            //------------------------------------------------------
            end;

            {SERVIDOR}
            if (Tipo = 1) then
            begin
            //------------------------------------------------------
            // {BOTOES DPI - 03/07}  (DOOM - SERVIDOR, RxBrutal)
            PosicionarBotao(Form1_DGL.RxBrutal,Form1_DGL.Label_Brutal,Form1_DGL.RxControle.Top + PassoBotao);

            Form1_DGL.RxBrutal.State:=tssOff;

            // {BOTOES DPI - 04/07}  (DOOM - SERVIDOR, RxDM)
            PosicionarBotao(Form1_DGL.RxDM,Form1_DGL.Label_DM,Form1_DGL.RxBrutal.Top + PassoBotao);

            Form1_DGL.RxDM.State:=tssOff;
            //------------------------------------------------------
            MostrarBrutal(True);
            MostrarDM(True);
            //------------------------------------------------------
            end;
          end;
       {QUAKE}
       8: begin
          CoolStuff_Global:='+name '+Trim(Form1_DGL.player_name.Text);

          MostrarBrutal(False);

            {SERVIDOR E CLIENTE}
            if (Tipo = 1) or (Tipo = 2) then
            begin
            //-------------------------------------------------------------
            //-------------------------------------------------------------
            Form1_DGL.RxOpcoes.State:=tssOff;
            PosicionarBotao(Form1_DGL.RxOpcoes     ,Form1_DGL.Label_Opcoes
                                                   ,Form1_DGL.RxControle.Top);
            Form1_DGL.RxDM.State:=tssOff;
            {BOTOES DPI - 05/07}
            PosicionarBotao(Form1_DGL.RxDM         ,Form1_DGL.Label_DM
                                                   ,Form1_DGL.RxOpcoes.Top + PassoBotao);
            Form1_DGL.RxQuakeServer.State:=tssOff;
            {BOTOES DPI - 06/07}
            PosicionarBotao(Form1_DGL.RxQuakeServer,Form1_DGL.Label_QuakeServer
                                                   ,Form1_DGL.RxDM.Top + PassoBotao);
            //-------------------------------------------------------------
            //-------------------------------------------------------------
            MostrarOpcoes(True);
            MostrarDM(DirectoryExists(Caminho_Global+'qw\'));
            MostrarQuakeServer( (Tipo = 1) and DirectoryExists(Caminho_Global + 'qw\') and (Form1_DGL.RxDM.State=tssOn));
            //---------------------------------------------
            end
            {SINGLE PLAYER}
            else
            begin
            //---------------------------------------------
            MostrarOpcoes(False);
            MostrarDM(False);
            MostrarQuakeServer(False);
            //---------------------------------------------
            end;

          end;
   {HERETIC + HEXEN + WOLFENSTEIN 3D + SPEAR OF DESTINY}
   6,7,
   12,13: begin
          //---------------------------------------------
          MostrarBrutal(False);
          MostrarOpcoes(False);
          MostrarQuakeServer(False);

          //---------------------------------------------

            {SINGLE PLAYER - CLIENTE}
            if (Tipo = 0) or (Tipo = 2) then
            begin
            //----------------------------------------
            MostrarOpcoes(False);
            MostrarDM(False);
            //----------------------------------------
            end;
            {SERVIDOR}
            if (Tipo = 1) then
            begin
            //--------------------------------------------------
            // {BOTOES DPI - 07/07}  (HERETIC/HEXEN/WOLF - SERVIDOR, RxDM)
            PosicionarBotao(Form1_DGL.RxDM,Form1_DGL.Label_DM,Form1_DGL.RxControle.Top + PassoBotao);

            Form1_DGL.RxDM.State:=tssOff;
            //--------------------------------------------------
            MostrarDM(True);
            //--------------------------------------------------
            end;
          end;
     {BLOOD + CONSTRUCTOR + DUKE NUKEM 3D + RISE OF THE TRIAD + SHADOW WARRIOR + WARCRAFT II}
     else
     begin
     //---------------------------------------------
     MostrarBrutal(False);
     MostrarOpcoes(False);
     MostrarDM(False);
     MostrarQuakeServer(False);
     //---------------------------------------------
     end;

  end; {END - CASE id of}

end;
//------------------------------------------------------------------------------
//------------------------------------------------------------------------------
function GrupoCores(Game: Integer): Integer;
begin

  case Game of
    3,4: Result := 1; // Doom
      6: Result := 2; // Heretic
      7: Result := 3; // Hexen
      8: Result := 4; // Quake
  12,13: Result := 5; // Wolfenstein
  else
  Result := 0;
  end;

end;
//------------------------------------------------------------------------------
//------------------------------------------------------------------------------
procedure Lista_Cores(Game: Integer);
var
Config_Game,Nome_Game:String;
i,ValorInt,Grupo:Integer;
Config_Fisico:TStringList;
Arquivo_INI:TIniFile;
begin
Grupo:=GrupoCores(Game);

  if (Game = 8) then
  Config_Game := ExtractFilePath(Application.ExeName) +
                 Array_Games[Game][3] + 'id1\' + Array_Games[Game][6]
  else
  Config_Game := ExtractFilePath(Application.ExeName) +
                 Array_Games[Game][3] + Array_Games[Game][6];

Nome_Game := UpperCase(ExtractName(Array_Games[id][5]));

  if Grupo <> UltimoGrupoCores then
  begin

    with Form1_DGL.combo_color.Items do
    begin
    BeginUpdate;
      Try
      //--------------------------------------------------------
      Clear;

        {================ DOOM =================}
        if (Game = 3) or (Game = 4) then
        begin
        Add(IntToStr($008000));
        Add(IntToStr($808080));
        Add(IntToStr(RGB(160,82,45)));
        Add(IntToStr(RGB(171,8,8)));
        Add(IntToStr($D3D3D3));
        Add(IntToStr(RGB(245,222,179)));
        Add(IntToStr($0000FF));
        Add(IntToStr($FF0000));
        end;

        {================ HERETIC ==============}
        if Game = 6 then
        begin
        Add(IntToStr(RGB(85,107,47)));
        Add(IntToStr(RGB(255,165,0)));
        Add(IntToStr(RGB(171,8,8)));
        Add(IntToStr(RGB(0,0,179)));
        Add(IntToStr(RGB(160,82,45)));
        Add(IntToStr($D3D3D3));
        Add(IntToStr(RGB(245,222,179)));
        Add(IntToStr($0000FF));
        Add(IntToStr(RGB(51,51,255)));
        Add(IntToStr(RGB(205,133,63)));
        end;

        {================ HEXEN ================}
        if Game = 7 then
        begin
        Add(IntToStr(RGB(0,0,179)));
        Add(IntToStr(RGB(171,8,8)));
        Add(IntToStr(RGB(255,165,0)));
        Add(IntToStr(RGB(85,107,47)));
        Add(IntToStr($008000));
        Add(IntToStr($808080));
        Add(IntToStr(RGB(160,82,45)));
        Add(IntToStr($800080));
        end;

        {================ QUAKE ================}
        if Game = 8 then
        begin
        Add(IntToStr(RGB(255,255,255)));
        Add(IntToStr(RGB(88,61,18)));
        Add(IntToStr(RGB(139,139,203)));
        Add(IntToStr(RGB(107,107,11)));
        Add(IntToStr(RGB(127,0,0)));
        Add(IntToStr(RGB(132,110,50)));
        Add(IntToStr(RGB(158,72,51)));
        Add(IntToStr(RGB(227,179,151)));
        Add(IntToStr(RGB(171,139,163)));
        Add(IntToStr(RGB(187,115,159)));
        Add(IntToStr(RGB(219,195,187)));
        Add(IntToStr(RGB(111,131,123)));
        Add(IntToStr(RGB(255,243,27)));
        Add(IntToStr(RGB(0,0,255)));
        end;

        {================ WOLF =================}
        if (Game = 12) or (Game = 13) then
        begin
        Add(IntToStr($008000));
        Add(IntToStr($808080));
        Add(IntToStr(RGB(160,82,45)));
        Add(IntToStr($0000FF));
        Add(IntToStr($00FFFF));
        Add(IntToStr($A0C8FF));
        Add(IntToStr($800080));
        Add(IntToStr($808000));
        end;

      //--------------------------------------------------------
      Finally
      EndUpdate;
      end;
      //--------------------------------------------------------
    end;

    UltimoGrupoCores := Grupo;

  end;

  {================ QUAKE ================}
  if Game = 8 then
  begin
  Config_Fisico := TStringList.Create;
    try
    Config_Fisico.LoadFromFile(Config_Game);

      for i := 0 to Config_Fisico.Count - 1 do
      begin
        if Pos('_cl_color "0"', Config_Fisico[i]) = 1 then
        begin
        Form1_DGL.combo_color.ItemIndex := 0;
        Break;
        end
        else
        begin
          if Pos('_cl_color ', Config_Fisico[i]) = 1 then
          begin
            if ExtrairNumeroEntreAspas(Config_Fisico[i], ValorInt) then
            Form1_DGL.combo_color.ItemIndex := Quake_Color(ValorInt);
          Break;
          end;
        end;
      end;

    finally
    Config_Fisico.Free;
    end;

  end;

  if (Array_Games[Game][7] = 'ZDOOM') then
  begin
    if (Game = 4) or (Game = 12) or (Game = 13) then
    Nome_Game := 'Doom';

    if Form1_DGL.combo_doom.ItemIndex = 0 then
    begin
    Arquivo_INI := TIniFile.Create(Config_Game);
      try
        if Arquivo_INI.ReadString(Nome_Game+'.Player','colorset','') <> '' then
        Form1_DGL.combo_color.ItemIndex := StrToInt(Arquivo_INI.ReadString(Nome_Game+'.Player','colorset',''));
      finally
      Arquivo_INI.Free;
      end;
    end
    else
    begin
      if Form1_DGL.combo_color.Items.Count = 8 then
      Form1_DGL.combo_color.Items.Add(IntToStr($000167E5));

      Form1_DGL.combo_color.ItemIndex := 8;
    end;
  end;

end;
//------------------------------------------------------------------------------
//------------------------------------------------------------------------------
procedure Deleta_Lixo(Pasta_Game,Single_EXE,Multi_EXE:String);
var
Pasta_App:String;
begin
Pasta_App:=ExtractFilePath(Application.ExeName)+Pasta_Game;

if FileExists(Pasta_App+'stderr.txt') then
DeleteFile(PChar(Pasta_App+'stderr.txt'));

if FileExists(Pasta_App+'stdout.txt') then
DeleteFile(PChar(Pasta_App+'stdout.txt'));

if FileExists(Pasta_App+ExtractName(Single_EXE)+'_dosbox.conf')then
DeleteFile(PChar(Pasta_App+ExtractName(Single_EXE)+'_dosbox.conf'));

if FileExists(Pasta_App+ExtractName(Multi_EXE)+'_dosbox.conf')then
DeleteFile(PChar(Pasta_App+ExtractName(Multi_EXE)+'_dosbox.conf'));

//----------------------------------------------
{BLOOD}
//----------------------------------------------
if (id = 1) then
begin
  if FileExists(Pasta_App+'phobos.ini') then
  DeleteFile(PChar(Pasta_App+'phobos.ini'));
end;
//----------------------------------------------

//----------------------------------------------
{QUAKE / QUAKEWORLD}
//----------------------------------------------
if (id = 8) then
begin
  if FileExists(Pasta_App+'id1\autoexec.cfg') then
  DeleteFile(PChar(Pasta_App+'id1\autoexec.cfg'));

  if FileExists(Pasta_App+'hipnotic\autoexec.cfg') then
  DeleteFile(PChar(Pasta_App+'hipnotic\autoexec.cfg'));

  if FileExists(Pasta_App+'rogue\autoexec.cfg') then
  DeleteFile(PChar(Pasta_App+'rogue\autoexec.cfg'));

  if FileExists(Pasta_App+'qw\autoexec.cfg') then
  DeleteFile(PChar(Pasta_App+'qw\autoexec.cfg'));
end;
//----------------------------------------------

end;
//------------------------------------------------------------------------------
//------------------------------------------------------------------------------
function Config_Tela(On_Off:Boolean):Boolean;
begin

 if On_Off = False then
 begin
 Form1_DGL.Enabled:=False;
 //---------------------------------------------------------
 SetVisible(Form1_DGL.loading_panel, True);
 Form1_DGL.gif_texto.Caption:=Lang_DGL(38);
 Form1_DGL.Timer2.Enabled:=True;

   {QUAKEWORLD SERVER DEDICADO - MANTEM O IMG_GAME VISIVEL}
   if (id = 8) and (Form1_DGL.RxQuakeServer.State=tssOn) and (not Phobos_Ativo) then
   begin
   UIUtils.SetVisible(Form1_DGL.img_game, True);
   UIUtils.SetVisible(Form1_DGL.gif_dos , False);
   end
   else
   begin
   UIUtils.SetVisible(Form1_DGL.img_game, False);
   UIUtils.SetVisible(Form1_DGL.gif_dos , True);
   end;
   
 SetEnabled(Form1_DGL.btn_start, False);
 //---------------------------------------------------------
 end
 else
 begin
 Form1_DGL.Enabled:=True;
 //-------------------------------------
 SetVisible(Form1_DGL.loading_panel, False);
 Form1_DGL.Timer2.Enabled:=False;
 
  SetVisible(Form1_DGL.img_game , not Phobos_Ativo);
  SetVisible(Form1_DGL.gif_dos  , Phobos_Ativo);
 SetEnabled(Form1_DGL.btn_start, True);
 //-------------------------------------
   if (Form1_DGL.check_servidor.Enabled = True) and (Array_Games[id][7] = 'ZDOOM') then
   begin
   Form1_DGL.StatusBar1.Panels[1].Text:='';
   Form1_DGL.IMG_STATUS.Picture:=Nil;
   end;
 //-------------------------------------
 end;

Result:=On_Off;
end;
//------------------------------------------------------------------------------
//------------------------------------------------------------------------------
function AppAberto(const NomeExe: string): Boolean;
var
Snap: THandle;
ProcEntry: TProcessEntry32;
begin
Result := False;
Snap := CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0);

  if Snap = INVALID_HANDLE_VALUE then
  Exit;

  try
  ProcEntry.dwSize := SizeOf(TProcessEntry32);

    if Process32First(Snap, ProcEntry) then
    repeat
      // ProcEntry.szExeFile é PChar ANSI no Delphi 7
      if AnsiSameText(string(ProcEntry.szExeFile), NomeExe) then
      begin
      Result := True;
      Break;
      end;

    until not Process32Next(Snap, ProcEntry);

  finally
    CloseHandle(Snap);
  end;

end;
//------------------------------------------------------------------------------
//------------------------------------------------------------------------------
function ExtractNamePath(path: String):String;
var
pathAjustado:String;
begin
pathAjustado:=path;

 if FileExists(pathAjustado) then
 pathAjustado:=ExtractFileDir(pathAjustado);

Result:=ExtractFileName(ExcludeTrailingPathDelimiter(pathAjustado));
end;
//------------------------------------------------------------------------------
//------------------------------------------------------------------------------
procedure Funcao_Config_Opcoes;
var
Config_Game,DoomSkin:String;
Game_Existe,ZDOOM_Mouse:Boolean;
Arquivo_DOSBOX_Fisico:TStringList;
ZDOOM_INI: TMemIniFile;
i:Integer;
Arquivo_Blood_Default,Arquivo_Blood_Atual: File of Byte;
begin
if Instalando then
Exit;

//-------------------------------------------------------------------------
Game_Existe:=JogoInstalado(id);
//-------------------------------------------------------------------------

BeginUIUpdate(Form1_DGL);
Try
//----------------------------------------------------------

//-------------------
ResetarBotoesInterno;
//-------------------

 if (Game_Existe = False) then
 begin
 SetVisible(Form1_DGL.gif_dos, True);
 //----------------------------------------
 SetVisible(Form1_DGL.gif_dos, False);
 MostrarLogo (Array_Games[id][1]);
 MostrarFundo(Marcas[id]);
 //----------------------------------------
 HabilitaPlayer(False);
 SetVisible(Form1_DGL.combo_color, False);
 SetVisible(Form1_DGL.combo_doom , False);
 //----------------------------------------
 MostrarControle(False);
 MostrarSensibilidade(False);
 //----------------------------------------
 MostrarBrutal(False);
 MostrarOpcoes(False);
 MostrarDM(False);
 //----------------------------------------
 SetEnabled(Form1_DGL.ip_local   , False);
 SetEnabled(Form1_DGL.ip_internet, False);
 SetEnabled(Form1_DGL.ip_porta   , False);
 //--------------------------------------------
 SetEnabled(Form1_DGL.Refresh_Lan     , False);
 SetEnabled(Form1_DGL.Refresh_Internet, False);
 //--------------------------------------------
 HabilitaTipoGame(False);
 //-------------------------------------
 SetEnabled(Form1_DGL.Label1, False);
 SetEnabled(Form1_DGL.Label2, False);
 SetEnabled(Form1_DGL.Label3, False);
 //-------------------------------------
 SetEnabled(Form1_DGL.btn_start, False);
 //-------------------------------------
 end
 else
 begin
 SetVisible(Form1_DGL.gif_dos, False);
 //-----------------------------------
 MostrarLogo (Array_Games[id][1]);
 MostrarFundo(Marcas[id]);
 //-----------------------------------

 Form1_DGL.cont_player.Text:='2';

   //------------------------------------------
   {DEBUG MODE}
   //------------------------------------------
   if Form1_DGL.menu_debug.Checked = False then
   begin
   Form1_DGL.StatusBar1.Panels[1].Text:='';
   Form1_DGL.IMG_STATUS.Picture:=Nil;
   end;
   //------------------------------------------

 HabilitaTipoGame(True);

   //---------------------------------------------------
   {HABILITAR SELEÇÃO TECLADO OU MOUSE}
   //---------------------------------------------------
   case id of
   {BLOOD + DOOM + DOOM 2 + DUKE NUKEM 3D + HERETIC + HEXEN + SHADOW WARRIOR + WOLFENSTEIN 3D}
1,3,4,5,6,7,10,12: begin
                   //-------------------------------------
                   {MOUSE - HABILITAR}
                   //-------------------------------------
                   MostrarControle(True);
                   //-------------------------------------

                     //------------------------------------------------------------------------------------------------------------------
                     {DOOM + DOOM II + HERETIC + HEXEN + WOLFENSTEIN 3D - COPIA O ARQUIVO .INI ORIGINAL}
                     //------------------------------------------------------------------------------------------------------------------
                     case id of
                       3,4,6,7,12: begin
                                     if not FileExists(IncludeTrailingPathDelimiter(Caminho_Global)+Array_Games[id][6]) then
                                     CopyFile(pchar(Pasta_INI_Global+Array_Games[id][6]),pchar(Caminho_Global+Array_Games[id][6]),False);
                                   end;
                     end;
                     //------------------------------------------------------------------------------------------------------------------

                     //-------------------------------------
                     {DOOM + DOOM II - BRUTAL DOOM}
                     //-------------------------------------
                     if (id = 3) or (id = 4) then
                     MostrarBrutal(True)
                     else
                     MostrarBrutal(False);
                     //-------------------------------------

                     //---------------------------------------------------------------------
                     {BLOOD + DUKE NUKEM 3D + SHADOW WARRIOR}
                     //---------------------------------------------------------------------
                     if (id = 1) or (id = 5) or (id = 10) then
                     begin
                     //------------------------
                     Mouse_Global:=0;
                     //------------------------

                       if not FileExists(IncludeTrailingPathDelimiter(Caminho_Global)+'BMOUSE.EXE') then
                       CopyFile(pchar(Pasta_INI_Global+'data\BMOUSE.EXE'),pchar(Caminho_Global+'BMOUSE.EXE'),False);

                       if not FileExists(IncludeTrailingPathDelimiter(Caminho_Global)+'nolfblim.com') then
                       CopyFile(pchar(Pasta_INI_Global+'data\nolfblim.com'),pchar(Caminho_Global+'nolfblim.com'),False);

                       {SHADOW WARRIOR - TWIN DRAGON - VERSÃO GOG}
                       if (id = 10) and (SW_DLC_Exists(2) = True) and (SW_DLC_Archive(2) = 'sw.exe') then
                       begin
                         if not FileExists(IncludeTrailingPathDelimiter(Caminho_Global)+'dragon\BMOUSE.EXE') then
                         CopyFile(pchar(Pasta_INI_Global+'data\BMOUSE.EXE'),pchar(Caminho_Global+'dragon\BMOUSE.EXE'),False);

                         if not FileExists(IncludeTrailingPathDelimiter(Caminho_Global)+'dragon\nolfblim.com') then
                         CopyFile(pchar(Pasta_INI_Global+'data\nolfblim.com'),pchar(Caminho_Global+'dragon\nolfblim.com'),False);
                       end;

                       //-------------------------------------------------------------------------------------------------------
                       {BLOOD - ARQUIVOS .INI}
                       //-------------------------------------------------------------------------------------------------------
                       if (id = 1) then
                       begin

                         if FileExists(IncludeTrailingPathDelimiter(Caminho_Global)+'cryptic.exe') and (not FileExists(IncludeTrailingPathDelimiter(Caminho_Global)+'CPMULTI.EXE')) then
                         CopyFile(pchar(Pasta_INI_Global+'data\CPMULTI.EXE'),pchar(Caminho_Global+'CPMULTI.EXE'),False);

                         if not FileExists(IncludeTrailingPathDelimiter(Caminho_Global)+'blood.ini') then
                         begin

                           if FileExists(IncludeTrailingPathDelimiter(Caminho_Global)+'cryptic.exe') then
                           CopyFile(pchar(Pasta_INI_Global+'cryptic.ini'),pchar(Caminho_Global+'blood.ini'),False)
                           else
                           CopyFile(pchar(Pasta_INI_Global+'blood.ini'  ),pchar(Caminho_Global+'blood.ini'),False);

                         end
                         else
                         begin

                           if FileExists(IncludeTrailingPathDelimiter(Caminho_Global)+'cryptic.exe') then
                           begin
                           //---------------------------------------------------------------
                           AssignFile(Arquivo_Blood_Default,Pasta_INI_Global+'cryptic.ini'); //PASTA CONFIG
                           AssignFile(Arquivo_Blood_Atual  ,Caminho_Global  +'blood.ini'  ); //PASTA DO JOGO
                           Reset(Arquivo_Blood_Default);
                           Reset(Arquivo_Blood_Atual);
                           //---------------------------------------------------------------

                             if FileSize(Arquivo_Blood_Default) > FileSize(Arquivo_Blood_Atual) then
                             CopyFile(pchar(Pasta_INI_Global+'cryptic.ini'),pchar(Caminho_Global+'blood.ini'),False);

                           //-------------------------------
                           CloseFile(Arquivo_Blood_Default); //PASTA CONFIG
                           CloseFile(Arquivo_Blood_Atual);   //PASTA DO JOGO
                           //-------------------------------
                           end;

                         end;

                       end;
                       //-------------------------------------------------------------------------------------------------------

                       //-------------------------------------
                       {SENSIBILIDADE DO MOUSE - PADRÃO STEAM}
                       //-------------------------------------
                       {BLOOD + DUKE NUKEM 3D}
                       if (id = 1) or (id = 5) then
                       begin
                       MouseAnalogX:=ID_MouseAnalogX;
                       MouseAnalogY:=ID_MouseAnalogY;
                       end
                       {SHADOW WARRIOR}
                       else
                       begin
                       MouseAnalogX:=SW_MouseAnalogX;
                       MouseAnalogY:=SW_MouseAnalogY;
                       end;
                       //-------------------------------------

                     MostrarSensibilidade(Form1_DGL.RxControle.State=tssOn);
                     end
                     else
                     MostrarSensibilidade(False);
                     //---------------------------------------------------------------------

                   //---------------------------------------------
                   Config_Game:=Caminho_Global+Array_Games[id][6];
                   //---------------------------------------------

                     {INÍCIO - IF 'ZDOOM'}
                     if Array_Games[id][7] = 'ZDOOM' then
                     begin
                     ZDOOM_INI:=TMemIniFile.Create(Caminho_Global + Array_Games[id][6]);

                     DoomSkin:=ZDOOM_INI.ReadString('Doom.Player', 'skin', 'base');
                     Form1_DGL.combo_color.Enabled:=DoomSkin <> 'Phobos';

                       try
                         if DoomSkin = 'Phobos' then
                         Form1_DGL.combo_doom.ItemIndex:=1
                         else
                         Form1_DGL.combo_doom.ItemIndex:=0;

                       ZDOOM_Mouse:= SameText(ZDOOM_INI.ReadString('GlobalSettings', 'use_mouse', ''),'true');

                       Form1_DGL.RxControle.State:=TToggleSwitchState(Ord(ZDOOM_Mouse));

                         if ZDOOM_Mouse then
                         SetCaption(Form1_DGL.Label_Controle, 'MOUSE')
                         else
                         SetCaption(Form1_DGL.Label_Controle, Lang_DGL(18));

                       finally
                       FreeAndNil(ZDOOM_INI);
                       end;

                     end
                     {FIM - IF 'ZDOOM'}
                     {INÍCIO - ELSE 'DOSBOX'}
                     else if Array_Games[id][7] = 'DOSBOX' then
                     begin
                     Arquivo_DOSBOX_Fisico:=TStringList.Create;
                     Arquivo_DOSBOX_Fisico.LoadFromFile(Config_Game);

                       {INÍCIO - FOR}
                       for i:=0 to Arquivo_DOSBOX_Fisico.Count-1 do
                       begin
                         //---------------------------------------------------------------------
                         {BLOOD + DUKE NUKEM 3D + SHADOW WARRIOR}
                         //---------------------------------------------------------------------
                         if (id = 1) or (id = 5) or (id = 10) then
                         begin
                           //----------------------------------------------------------------------------
                           {PADRÃO DA SENSIBILIDADE DO MOUSE - 01/02}
                           //----------------------------------------------------------------------------
                           if (id = 10) then
                           begin
                           ReplaceLinePrefix(Arquivo_DOSBOX_Fisico,'MouseAnalogScale0 = ' ,'MouseAnalogScale0 = ' +IntToStr(SW_MouseAnalogX));
                           ReplaceLinePrefix(Arquivo_DOSBOX_Fisico,'MouseAnalogScale1 = -','MouseAnalogScale1 = -'+IntToStr(SW_MouseAnalogY));
                           end
                           else
                           begin
                           ReplaceLinePrefix(Arquivo_DOSBOX_Fisico,'MouseAnalogScale0 = ' ,'MouseAnalogScale0 = ' +IntToStr(ID_MouseAnalogX));
                           ReplaceLinePrefix(Arquivo_DOSBOX_Fisico,'MouseAnalogScale1 = -','MouseAnalogScale1 = -'+IntToStr(ID_MouseAnalogY));
                           end;
                           //----------------------------------------------------------------------------
                           if Pos('ControllerType = 3',Arquivo_DOSBOX_Fisico[i]) = 1 then
                           begin
                           Form1_DGL.RxControle.State:=tssOn;
                           SetCaption(Form1_DGL.Label_Controle, 'MOUSE');
                           end
                           else
                           begin
                           Form1_DGL.RxControle.State:=tssOff;
                           SetCaption(Form1_DGL.Label_Controle, Lang_DGL(18));
                           end;
                           //----------------------------------------------------------------------------
                         MostrarSensibilidade(Form1_DGL.RxControle.State=tssOn);
                         end;
                       //--------------------------------------------------------------
                       end;
                       {FIM - FOR}

                       //---------------------------------------------------------------------------------
                       {PADRÃO DA SENSIBILIDADE DO MOUSE - 02/02}
                       //---------------------------------------------------------------------------------
                       if ((id = 1) or (id = 5) or (id = 10)) and (Form1_DGL.RxSense.Visible = False) then
                       Arquivo_DOSBOX_Fisico.SaveToFile(Config_Game);
                       //---------------------------------------------------------------------------------

                     Arquivo_DOSBOX_Fisico.Free;
                     end;
                     {FIM - ELSE 'DOSBOX'}

   end;
   {FIM - CASE}

   //----------------------------------------------------------------------------------------------------------------------
   {QUAKE}
   //----------------------------------------------------------------------------------------------------------------------
   8: begin
      MostrarControle(False);
      MostrarSensibilidade(False);

        {QUAKEWORLD - COPIA ARQUIVO CONFIG PADRÃO}
        if not FileExists(Caminho_Global+'qw\'+Array_Games[id][6]) then
        CopyFile(pchar(Pasta_INI_Global+'\quake\'+Array_Games[id][6]),pchar(Caminho_Global+'qw\'+Array_Games[id][6]),False);

        if not FileExists(Caminho_Global+'id1\-[swt]-namefun.exe') then
        CopyFile(pchar(Pasta_INI_Global+'quake\-[swt]-namefun.exe'),pchar(Caminho_Global+'id1\-[swt]-namefun.exe'),False);

        try
          if not DirectoryExists(Caminho_Global+'id1\skins\') then
          CreateDir(Caminho_Global+'id1\skins\');
        finally
          if not FileExists(Caminho_Global+'id1\skins\base.pcx') then
          CopyFile(pchar(Pasta_INI_Global+'\quake\base.pcx'),pchar(Caminho_Global+'id1\skins\base.pcx'),False);
        end;

      end;
   //----------------------------------------------------------------------------------------------------------------------
   else
   begin
   MostrarControle(False);
   MostrarSensibilidade(False);
   end;
   end;
   //---------------------------------------------------

   //---------------------------------------------------
   {SERVIDOR E CLIENTE}
   //---------------------------------------------------
   if Form1_DGL.check_single.Checked = True then
   Modo_Game(0)
   else
   begin

     {SERVIDOR}
     if Form1_DGL.check_servidor.Checked = True then
     Modo_Game(1);
     {CLIENTE}
     if Form1_DGL.check_cliente.Checked  = True then
     Modo_Game(2);

     //---------------------------------------------------------
     {HABILITA O MODO DE SELEÇÃO DE CORES/SKIN DE PERSONAGEM}
     //---------------------------------------------------------
     case id of
       3,4,6, {DOOM - DOOM 2 - HERETIC - HEXEN}
      7,8,12: {QUAKE - WOLFENSTEIN 3D}
     begin
     SetVisible(Form1_DGL.combo_color, True);
     Lista_Cores(id);
     end;
     else
     SetVisible(Form1_DGL.combo_color, False);
     MostrarOpcoes(False);
     MostrarDM(False);
     end;
     //---------------------------------------------------------
     {DOOM 2 - SKINS}
     SetVisible(Form1_DGL.combo_doom, (id = 4));
     //---------------------------------------------------------

     //---------------------------------------------------------
     {HABILITA A QUANTIDADE MÁXIMA DE JOGADORES SUPORTADO}
     //---------------------------------------------------------
     case id of
     1,5,9,10, {BLOOD - DUKE NUKEM 3D - RISE OF THE TRIAD - SHADOW WARRIOR}
     3,4,6,7,  {DOOM - DOOM 2 - HERETIC - HEXEN}
       12:     {WOLFENSTEIN 3D}
     begin
     HabilitaPlayer(True);

       {MÁXIMO 11 JOGADORES - RISE OF THE TRIAD}
       if (id = 9) then
       Form1_DGL.cont_seta.Max:=11
       {MÁXIMO 8 JOGADORES}
       else
       Form1_DGL.cont_seta.Max:=8;
       
     end;

     2,8,11: {CONSTRUCTOR - QUAKE - WARCRAFT II}
     begin
     SetEnabled(Form1_DGL.label_name , True);
     SetEnabled(Form1_DGL.player_name, True);

       {MÁXIMO 4 JOGADORES - QUAKE}
       if (id = 8) and (Form1_DGL.check_servidor.Checked = True) then
       Form1_DGL.cont_seta.Max:=4;

     SetEnabled(Form1_DGL.cont_player, ((id = 8) and (Form1_DGL.check_servidor.Checked = True)));
     SetEnabled(Form1_DGL.cont_seta  , ((id = 8) and (Form1_DGL.check_servidor.Checked = True)));
     end;

     end; //END - CASE
   end; //END - SINGLE PLAYER
 end; //END - Game_Existe = False
AtualizarBotaoJogo(id);
//---------------------------------------------------

//----------------------------------------------------------
Finally
EndUIUpdate(Form1_DGL);
end;
//----------------------------------------------------------
end;
//------------------------------------------------------------------------------
//------------------------------------------------------------------------------
function ExtractName(const Filename:String):String;
var
aExt:String;
aPos:Integer;
begin
aExt := ExtractFileExt(Filename);
Result := ExtractFileName(Filename);
if aExt <> '' then
   begin
   aPos := Pos(aExt,Result);
   if aPos > 0 then
      begin
      Delete(Result,aPos,Length(aExt));
      end;
   end;
end;
//------------------------------------------------------------------------------
//------------------------------------------------------------------------------
initialization

finalization
CacheFinal.Free;

end.






