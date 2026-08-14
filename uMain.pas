unit uMain;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes,
  System.Variants, System.IOUtils, System.IniFiles,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs, FMX.DialogService,
  FMX.DialogService.Async,
  FMX.Layouts, FMX.Controls.Presentation, FMX.StdCtrls, FMX.Objects,
  FMX.Gestures, FMX.Ani, System.JSON, FMX.Edit,
  System.Net.HttpClient, System.Net.URLClient, System.DateUtils,
  FMX.Memo.Types, FMX.ScrollBox, FMX.Memo, REST.JSON;

const
  ESP32_BASE_URL       = 'http://192.168.4.1';
  POLL_INTERVAL_MS     = 3000;
  DEFAULT_VOLTAJE_MAX  = 2.400;

type
  TfrmMain = class(TForm)
    rectHeader: TRectangle;
    lblAppName: TLabel;
    lblLocation: TLabel;
    circStatus: TCircle;
    lblOnline: TLabel;
    rectTankCard: TRectangle;
    rectRoto: TRectangle;
    pathRotoBody: TPath;
    rectWater: TRectangle;
    lblPercent: TLabel;
    lblPctDesc: TLabel;
    lblVolume: TLabel;
    lblVolDesc: TLabel;
    rectBarTrack: TRectangle;
    rectBarFill: TRectangle;
    gridMetrics: TGridLayout;
    GestureManager1: TGestureManager;
    lblMetVal4: TLabel;
    lblMetLbl4: TLabel;
    VertScrollBox1: TVertScrollBox;
    recMetric4: TRectangle;
    btnConfig: TCircle;
    lblConfigIcon: TLabel;
    animBtnPress: TFloatAnimation;
    rectOverlay: TRectangle;
    animOverlay: TColorAnimation;
    rectModal: TRectangle;
    animModalIn: TFloatAnimation;
    rectHandle: TRectangle;
    editCapacidad: TEdit;
    btnCancelar: TButton;
    btnGuardar: TButton;
    lblModalTitle: TLabel;
    lblModalSub: TLabel;
    lblCapLabel: TLabel;
    expRaw: TExpander;
    layRawContent: TLayout;
    Layout1: TLayout;
    lblRawKey1: TLabel;
    lblRawVal1: TLabel;
    Layout2: TLayout;
    lblRawKey2: TLabel;
    lblRawVal2: TLabel;
    Layout3: TLayout;
    lblRawKey3: TLabel;
    lblRawVal3: TLabel;
    Layout4: TLayout;
    lblRawKey4: TLabel;
    lblRawVal4: TLabel;
    Layout5: TLayout;
    lblRawKey5: TLabel;
    lblRawVal5: TLabel;
    Layout6: TLayout;
    lblRawKey6: TLabel;
    lblRawVal6: TLabel;
    expLog: TExpander;
    memLOG: TMemo;
    lytBottom: TLayout;
    btnPerfilesGuardados: TButton;
    rectPerfiles: TRectangle;
    animPerfiles: TColorAnimation;
    rectMoPerfiles: TRectangle;
    animModalPerfIn: TFloatAnimation;
    rct2: TRectangle;
    btnCancelar1: TButton;
    btnAceptar: TButton;
    lblModalTitle1: TLabel;
    lblModalSub1: TLabel;
    lblAdvertencia1: TLabel;
    gridPerfiles: TGridLayout;
    rct: TRectangle;
    lblPerfil1: TLabel;
    lblLitros1: TLabel;
    rct1: TRectangle;
    lblPerfil2: TLabel;
    lblLitros2: TLabel;
    rct3: TRectangle;
    lblPerfil3: TLabel;
    lblLitros3: TLabel;
    rct4: TRectangle;
    lblPerfil4: TLabel;
    lblLitros4: TLabel;
    btnGuardarConf: TButton;
    btnGuardarConf2: TButton;
    btnGuardarConf3: TButton;
    btnGuardarConf4: TButton;
    rbUsar: TRadioButton;
    rbUsar1: TRadioButton;
    rbUsar2: TRadioButton;
    rbUsar3: TRadioButton;

    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure btnConfigClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
    procedure btnGuardarClick(Sender: TObject);
    procedure rectOverlayClick(Sender: TObject);
    procedure btnCalibrarClick(Sender: TObject);
    procedure btnPerfilesGuardadosClick(Sender: TObject);
    procedure rectPerfilesClick(Sender: TObject);
    procedure btnAceptarClick(Sender: TObject);
    procedure btnCancelar1Click(Sender: TObject);
    procedure lblPerfilClick(Sender: TObject);
    procedure btnGuardarConfClick(Sender: TObject);
    procedure FormShow(Sender: TObject);

    // NUEVO EVENTO WIFI
    //procedure btnGuardarWiFiClick(Sender: TObject);

  private
    FTimer             : TTimer;
    FOnline            : Boolean;
    FLastUpdate        : TDateTime;
    FUS                : TFormatSettings;
    FLogPath           : string;
    FIniPath           : string;
    FPerfilSeleccionado: Integer;
    FMostroOffline     : Boolean;
    FUltimaCapacidad   : Double;
    FUltimoVoltajeMax  : Double;
    FCapacidadTanque: Double;

    // NUEVA URL ACTUAL DEL ESP32
    FESP32BaseURL      : string;

    function  SlotDeSender(ASender: TObject): Integer;
    function  PerfilOcupado(ASlot: Integer): Boolean;
    function  SlotRadioSeleccionado: Integer;

    // NUEVO PARA WIFI
    //function  JsonEscape(const S: string): string;
    //procedure CargarConexionDesdeIni;
    //procedure GuardarConexionEnIni(const ABaseURL: string);

    procedure CargarPerfilesDesdeIni;
    procedure GuardarPerfilEnIni(ASlot: Integer; const ANombre: string;
                                 ACapacidad, AVoltajeMax: Double);
    procedure BorrarPerfil(ASlot: Integer);
    procedure UsarPerfil(ASlot: Integer);
    procedure InitLabels;
    procedure SetOnlineStatus(AOnline: Boolean);
    procedure PollSensor(Sender: TObject);
    procedure UpdateUI(AJSON: TJSONObject; AReceivedAt: TDateTime);
    procedure SetWaterLevel(APct: Single);
    procedure PostConfig(ACapacidad: Single);
    procedure PostConfigCompleta(ACapacidad, AVoltajeMax: Single);
    procedure CalibrateFullTank;
    procedure AddLogEntry(const ARawJSON: string; ATime: TDateTime);
    procedure CrearIniSiNoExiste;
    procedure GuardarCapacidadEnIni(const ACapacidad: Double);
    procedure CargarCapacidadDesdeIni;

    function NormalizarURL_ESP32(const AValor: string): string;
    function URL_ESP32(const AEndpoint: string): string;
    procedure CargarIPDesdeINI;
    procedure GuardarIPEnIni(const AURL: string);

  public
  end;

var
  frmMain: TfrmMain;

implementation

{$R *.fmx}

// ================================================================
// FORM CREATE / DESTROY
// ================================================================

procedure TfrmMain.FormCreate(Sender: TObject);
begin
  FUS := TFormatSettings.Create('en-US');

  FLogPath := IncludeTrailingPathDelimiter(System.IOUtils.TPath.GetDocumentsPath) + 'cisterna_log.txt';
  FIniPath := IncludeTrailingPathDelimiter(System.IOUtils.TPath.GetDocumentsPath) + 'Perfiles.ini';

  CrearIniSiNoExiste;
  CargarCapacidadDesdeIni;

  FESP32BaseURL := ESP32_BASE_URL;
  CargarIPDesdeIni;
  FESP32BaseURL := NormalizarURL_ESP32(FESP32BaseURL);

  FPerfilSeleccionado := 0;
  FOnline := False;
  FMostroOffline := False;
  FUltimaCapacidad := 0;
  FUltimoVoltajeMax := DEFAULT_VOLTAJE_MAX;

  InitLabels;
  CargarPerfilesDesdeIni;
  SetOnlineStatus(False);

  FTimer := TTimer.Create(Self);
  FTimer.Interval := POLL_INTERVAL_MS;
  FTimer.OnTimer := PollSensor;
  FTimer.Enabled := True;

  PollSensor(nil);
end;

procedure TfrmMain.FormDestroy(Sender: TObject);
begin
  if Assigned(FTimer) then
  begin
    FTimer.Enabled := False;
    FTimer.Free;
  end;
end;

procedure TfrmMain.FormShow(Sender: TObject);
begin

end;

// ================================================================
// HELPERS
// ================================================================

function TfrmMain.SlotDeSender(ASender: TObject): Integer;
begin
  if (ASender = lblPerfil1) or (ASender = btnGuardarConf)  then Result := 1
  else if (ASender = lblPerfil2) or (ASender = btnGuardarConf2) then Result := 2
  else if (ASender = lblPerfil3) or (ASender = btnGuardarConf3) then Result := 3
  else if (ASender = lblPerfil4) or (ASender = btnGuardarConf4) then Result := 4
  else Result := 0;
end;

function TfrmMain.PerfilOcupado(ASlot: Integer): Boolean;
var
  Ini      : TIniFile;
  Nombre   : string;
  Capacidad: Double;
begin
  Result := False;
  if not FileExists(FIniPath) then Exit;
  Ini := TIniFile.Create(FIniPath);
  try
    Nombre    := Ini.ReadString('Perfil' + IntToStr(ASlot), 'Nombre',     '');
    Capacidad := Ini.ReadFloat ('Perfil' + IntToStr(ASlot), 'CapacidadL', 0);
    Result    := (Trim(Nombre) <> '') and (Capacidad > 0);
  finally
    Ini.Free;
  end;
end;

function TfrmMain.SlotRadioSeleccionado: Integer;
begin
  if      rbUsar.IsChecked  then Result := 1
  else if rbUsar1.IsChecked then Result := 2
  else if rbUsar2.IsChecked then Result := 3
  else if rbUsar3.IsChecked then Result := 4
  else Result := 0;
end;

// ================================================================
// CARGAR PERFILES DESDE INI Y ACTUALIZAR UI
// ================================================================

procedure TfrmMain.CargarCapacidadDesdeIni;
var
  Ini: TIniFile;
begin
  FCapacidadTanque := 0;

  if not FileExists(FIniPath) then
    Exit;

  Ini := TIniFile.Create(FIniPath);
  try
    FCapacidadTanque :=
      Ini.ReadFloat('General','CapacidadTanque',0);
  finally
    Ini.Free;
  end;

  if FCapacidadTanque>0 then
    editCapacidad.Text:=FormatFloat('0.##',FCapacidadTanque);
end;

procedure TfrmMain.CargarIPDesdeINI;
var
  Ini: TIniFile;
  URLGuardada: string;
begin
  FESP32BaseURL := ESP32_BASE_URL;

  if not FileExists(FIniPath) then
    Exit;

  Ini := TIniFile.Create(FIniPath);
  try
    URLGuardada := Ini.ReadString('Conexion', 'ESP32BaseURL', ESP32_BASE_URL);
  finally
    Ini.Free;
  end;

  URLGuardada := NormalizarURL_ESP32(URLGuardada);

  if URLGuardada <> '' then
    FESP32BaseURL := URLGuardada
  else
    FESP32BaseURL := ESP32_BASE_URL;
end;

procedure TfrmMain.GuardarCapacidadEnIni(const ACapacidad: Double);
var
  Ini: TIniFile;
begin
  Ini := TIniFile.Create(FIniPath);
  try
    Ini.WriteFloat('General','CapacidadTanque',ACapacidad);
  finally
    Ini.Free;
  end;
end;

procedure TfrmMain.GuardarIPEnIni(const AURL: string);
var
  Ini: TIniFile;
begin
  Ini := TIniFile.Create(FIniPath);
  try
    Ini.WriteString('Conexion', 'ESP32BaseURL', NormalizarURL_ESP32(AURL));
  finally
    Ini.Free;
  end;
end;

procedure TfrmMain.CargarPerfilesDesdeIni;

  procedure RefrescarSlot(ASlot: Integer;
                           ALblNombre, ALblDatos: TLabel;
                           ABtnGuardar: TButton);
  var
    Ini       : TIniFile;
    Nombre    : string;
    Capacidad : Double;
    VoltajeMax: Double;
    Ocupado   : Boolean;
  begin
    if not FileExists(FIniPath) then
    begin
      ALblNombre.Text  := 'Conf ' + IntToStr(ASlot);
      ALblDatos.Text   := 'Sin configuracion';
      ABtnGuardar.Text := 'Guardar configuracion';
      Exit;
    end;

    Ini := TIniFile.Create(FIniPath);
    try
      Nombre     := Ini.ReadString('Perfil' + IntToStr(ASlot), 'Nombre',     '');
      Capacidad  := Ini.ReadFloat ('Perfil' + IntToStr(ASlot), 'CapacidadL', 0);
      VoltajeMax := Ini.ReadFloat ('Perfil' + IntToStr(ASlot), 'VoltajeMax', 0);
    finally
      Ini.Free;
    end;

    Ocupado := (Trim(Nombre) <> '') and (Capacidad > 0);

    if Ocupado then
    begin
      ALblNombre.Text  := Nombre;
      ALblDatos.Text   := FormatFloat('0.# L', Capacidad) +
                          ' / ' + FormatFloat('0.000 V', VoltajeMax);
      ABtnGuardar.Text := 'Sobreescribir configuracion';
    end
    else
    begin
      ALblNombre.Text  := 'Conf ' + IntToStr(ASlot);
      ALblDatos.Text   := 'Sin configuracion';
      ABtnGuardar.Text := 'Guardar configuracion';
    end;
  end;

begin
  RefrescarSlot(1, lblPerfil1, lblLitros1, btnGuardarConf);
  RefrescarSlot(2, lblPerfil2, lblLitros2, btnGuardarConf2);
  RefrescarSlot(3, lblPerfil3, lblLitros3, btnGuardarConf3);
  RefrescarSlot(4, lblPerfil4, lblLitros4, btnGuardarConf4);
end;

procedure TfrmMain.CrearIniSiNoExiste;
var
  Ini: TIniFile;
begin
  if FileExists(FIniPath) then
    Exit;

  Ini := TIniFile.Create(FIniPath);
  try
    Ini.WriteString('Perfil1', 'Nombre', '');
    Ini.WriteFloat('Perfil1', 'CapacidadL', 0);
    Ini.WriteFloat('Perfil1', 'VoltajeMax', 0);

    Ini.WriteString('Perfil2', 'Nombre', '');
    Ini.WriteFloat('Perfil2', 'CapacidadL', 0);
    Ini.WriteFloat('Perfil2', 'VoltajeMax', 0);

    Ini.WriteString('Perfil3', 'Nombre', '');
    Ini.WriteFloat('Perfil3', 'CapacidadL', 0);
    Ini.WriteFloat('Perfil3', 'VoltajeMax', 0);

    Ini.WriteString('Perfil4', 'Nombre', '');
    Ini.WriteFloat('Perfil4', 'CapacidadL', 0);
    Ini.WriteFloat('Perfil4', 'VoltajeMax', 0);

    Ini.WriteString('Conexion', 'ESP32BaseURL', 'http://192.168.4.1');
    Ini.WriteFloat('General', 'CapacidadTanque', 0);

  finally
    Ini.Free;
  end;
end;

// ================================================================
// GUARDAR PERFIL EN INI
// ================================================================

procedure TfrmMain.GuardarPerfilEnIni(ASlot: Integer; const ANombre: string;
                                       ACapacidad, AVoltajeMax: Double);
var
  Ini    : TIniFile;
  Seccion: string;
begin
  Seccion := 'Perfil' + IntToStr(ASlot);
  Ini     := TIniFile.Create(FIniPath);
  try
    Ini.WriteString(Seccion, 'Nombre',     ANombre);
    Ini.WriteFloat (Seccion, 'CapacidadL', ACapacidad);
    Ini.WriteFloat (Seccion, 'VoltajeMax', AVoltajeMax);
  finally
    Ini.Free;
  end;
  CargarPerfilesDesdeIni;
end;

// ================================================================
// BORRAR PERFIL
// ================================================================

procedure TfrmMain.BorrarPerfil(ASlot: Integer);
var
  Ini    : TIniFile;
  Seccion: string;
begin
  if MessageDlg('Seguro que deseas borrar este perfil?',
                TMsgDlgType.mtConfirmation,
                [TMsgDlgBtn.mbYes, TMsgDlgBtn.mbNo], 0) <> mrYes then Exit;

  Seccion := 'Perfil' + IntToStr(ASlot);
  Ini     := TIniFile.Create(FIniPath);
  try
    Ini.WriteString(Seccion, 'Nombre',     '');
    Ini.WriteFloat (Seccion, 'CapacidadL', 0.0);
    Ini.WriteFloat (Seccion, 'VoltajeMax', 0.0);
  finally
    Ini.Free;
  end;
  CargarPerfilesDesdeIni;
  ShowMessage('Perfil borrado.');
end;

// ================================================================
// USAR PERFIL
// ================================================================

procedure TfrmMain.UsarPerfil(ASlot: Integer);
var
  Ini       : TIniFile;
  Nombre    : string;
  Capacidad : Double;
  VoltajeMax: Double;
begin
  Ini := TIniFile.Create(FIniPath);
  try
    Nombre     := Ini.ReadString('Perfil' + IntToStr(ASlot), 'Nombre',     '');
    Capacidad  := Ini.ReadFloat ('Perfil' + IntToStr(ASlot), 'CapacidadL', 0);
    VoltajeMax := Ini.ReadFloat ('Perfil' + IntToStr(ASlot), 'VoltajeMax', 0);
  finally
    Ini.Free;
  end;

  if Trim(Nombre) = '' then begin ShowMessage('Este perfil esta vacio.'); Exit; end;
  if Capacidad < 10    then begin ShowMessage('Capacidad no valida.');     Exit; end;

  FPerfilSeleccionado  := ASlot;
  lblLocation.Text     := Nombre;
  rectPerfiles.Visible := False;
  PostConfigCompleta(Capacidad, VoltajeMax);
  ShowMessage('Perfil aplicado: ' + Nombre);
end;

// ================================================================
// CLICK EN NOMBRE DE PERFIL -> InputQuery para renombrar
// Conectar OnClick de lblPerfil1, lblPerfil2, lblPerfil3, lblPerfil4
// todos al mismo evento: lblPerfilClick
// ================================================================

procedure TfrmMain.lblPerfilClick(Sender: TObject);
var
  Slot        : Integer;
  NuevoNombre: string;
  Ini         : TIniFile;
begin
  Slot := SlotDeSender(Sender);

  if Slot = 0 then
    Exit;

  NuevoNombre := '';

  // Leer nombre actual del perfil
  if FileExists(FIniPath) then
  begin
    Ini := TIniFile.Create(FIniPath);
    try
      NuevoNombre := Ini.ReadString('Perfil' + IntToStr(Slot), 'Nombre', '');
    finally
      Ini.Free;
    end;
  end;

  TDialogService.InputQuery(
    'Nombre del perfil',
    ['Escribe el nombre para este espacio:'],
    [NuevoNombre],
    procedure(const AResult: TModalResult; const AValues: array of string)
    var
      NombreFinal: string;
      IniLocal   : TIniFile;
      Seccion    : string;
    begin
      try
        if AResult <> mrOk then
          Exit;

        if Length(AValues) = 0 then
          Exit;

        NombreFinal := Trim(AValues[0]);

        if NombreFinal = '' then
        begin
          TDialogServiceAsync.MessageDialog(
            'El nombre no puede estar vacio.',
            TMsgDlgType.mtWarning,
            [TMsgDlgBtn.mbOK],
            TMsgDlgBtn.mbOK,
            0,
            nil
          );
          Exit;
        end;

        Seccion := 'Perfil' + IntToStr(Slot);

        IniLocal := TIniFile.Create(FIniPath);
        try
          IniLocal.WriteString(Seccion, 'Nombre', NombreFinal);

          // Si apenas se está creando el perfil, guardar capacidad y voltaje actual
          if FUltimaCapacidad > 0 then
            IniLocal.WriteFloat(Seccion, 'CapacidadL', FUltimaCapacidad);

          if FUltimoVoltajeMax > 0 then
            IniLocal.WriteFloat(Seccion, 'VoltajeMax', FUltimoVoltajeMax);

        finally
          IniLocal.Free;
        end;

        CargarPerfilesDesdeIni;

        TDialogServiceAsync.MessageDialog(
          'Perfil guardado correctamente.',
          TMsgDlgType.mtInformation,
          [TMsgDlgBtn.mbOK],
          TMsgDlgBtn.mbOK,
          0,
          nil
        );

      except
        on E: Exception do
        begin
          TDialogServiceAsync.MessageDialog(
            'No se pudo guardar el perfil.' + sLineBreak +
            'Error: ' + E.Message + sLineBreak +
            'Ruta INI: ' + FIniPath,
            TMsgDlgType.mtError,
            [TMsgDlgBtn.mbOK],
            TMsgDlgBtn.mbOK,
            0,
            nil
          );
        end;
      end;
    end
  );
end;

// ================================================================
// CLICK EN GUARDAR / SOBREESCRIBIR CONFIGURACION
// Conectar OnClick de btnGuardarConf, btnGuardarConf2, 3 y 4
// todos al mismo evento: btnGuardarConfClick
// ================================================================

procedure TfrmMain.btnGuardarConfClick(Sender: TObject);
var
  Slot        : Integer;
  VoltMax     : Double;
  NombreActual: string;
  Ini         : TIniFile;
  Seccion     : string;
begin
  Slot := SlotDeSender(Sender);
  if Slot = 0 then Exit;

  // Verificar que ya llegaron datos del ESP32
  if FUltimaCapacidad < 10 then
  begin
    ShowMessage('Aun no hay datos del ESP32.' + sLineBreak +
                'Conéctate al sensor primero para que envíe la capacidad configurada.');
    Exit;
  end;

  // Leer nombre y voltaje existentes del slot
  NombreActual := '';
  VoltMax := FUltimoVoltajeMax;

  if FileExists(FIniPath) then
  begin
    Ini := TIniFile.Create(FIniPath);
    try
      Seccion      := 'Perfil' + IntToStr(Slot);
      NombreActual := Ini.ReadString(Seccion, 'Nombre',     '');
      VoltMax := Ini.ReadFloat(Seccion, 'VoltajeMax', FUltimoVoltajeMax);
    finally
      Ini.Free;
    end;
  end;

  if Trim(NombreActual) = '' then
    NombreActual := 'Conf ' + IntToStr(Slot);

  // Pedir confirmacion si ya tiene datos
  if PerfilOcupado(Slot) then
    if MessageDlg('Sobreescribir el perfil "' + NombreActual + '"?',
                  TMsgDlgType.mtConfirmation,
                  [TMsgDlgBtn.mbYes, TMsgDlgBtn.mbNo], 0) <> mrYes then Exit;

  GuardarPerfilEnIni(Slot, NombreActual, FUltimaCapacidad, VoltMax);
  ShowMessage('Guardado en ' + NombreActual + ' con ' +
              FormatFloat('0.# L', FUltimaCapacidad) + '.');
end;

// ================================================================
// ETIQUETAS FIJAS
// ================================================================

procedure TfrmMain.InitLabels;
begin
  lblMetLbl4.Text := 'Ultima lectura';
  lblMetVal4.Text  := '--';

  lblRawKey1.Text := 'nivel_pct';
  lblRawKey2.Text := 'volumen_L';
  lblRawKey3.Text := 'capacidad_L';
  lblRawKey4.Text := 'voltaje_V';
  lblRawKey5.Text := 'corriente_mA';
  lblRawKey6.Text := 'timestamp';

  lblRawVal1.Text := '--';
  lblRawVal2.Text := '--';
  lblRawVal3.Text := '--';
  lblRawVal4.Text := '--';
  lblRawVal5.Text := '--';
  lblRawVal6.Text := '--';
end;

function TfrmMain.NormalizarURL_ESP32(const AValor: string): string;
var
  URL, URLMinus: string;
begin
  URL := Trim(AValor);

  if URL = '' then
    Exit('');

  URLMinus := LowerCase(URL);

  // Si escriben solo 192.168.1.80, agrega http://
  if (not URLMinus.StartsWith('http://')) and
     (not URLMinus.StartsWith('https://')) then
  begin
    URL := 'http://' + URL;
  end;

  // Quitar diagonales finales
  while URL.EndsWith('/') do
    URL := URL.Substring(0, URL.Length - 1);

  // Si escriben por accidente /sensor, /data, /config o /panel,
  // se quita para guardar solo la URL base.
  URLMinus := LowerCase(URL);

  if URLMinus.EndsWith('/sensor') then
    URL := URL.Substring(0, URL.Length - Length('/sensor'))
  else if URLMinus.EndsWith('/data') then
    URL := URL.Substring(0, URL.Length - Length('/data'))
  else if URLMinus.EndsWith('/config') then
    URL := URL.Substring(0, URL.Length - Length('/config'))
  else if URLMinus.EndsWith('/panel') then
    URL := URL.Substring(0, URL.Length - Length('/panel'));

  Result := URL;
end;


// ================================================================
// ESTADO ONLINE / OFFLINE
// ================================================================

procedure TfrmMain.SetOnlineStatus(AOnline: Boolean);
begin
  FOnline := AOnline;

  if AOnline then
  begin
    circStatus.Fill.Color := TAlphaColorRec.Lime;
    lblOnline.Text := 'En línea';
  end
  else
  begin
    circStatus.Fill.Color := TAlphaColorRec.Gray;
    lblOnline.Text := 'Sin conexión';
  end;
end;

// ================================================================
// NIVEL VISUAL DEL AGUA
// ================================================================

procedure TfrmMain.SetWaterLevel(APct: Single);
var
  TankH, WaterH: Single;
begin
  if APct < 0   then APct := 0;
  if APct > 100 then APct := 100;
  TankH  := rectRoto.Height;
  WaterH := TankH * (APct / 100.0);
  rectWater.Height     := WaterH;
  rectWater.Position.Y := TankH - WaterH;
  rectBarFill.Width    := rectBarTrack.Width * (APct / 100.0);
end;

// ================================================================
// ACTUALIZAR UI CON JSON DEL SENSOR
// ================================================================

procedure TfrmMain.UpdateUI(AJSON: TJSONObject; AReceivedAt: TDateTime);
var
  NivelPct : Double;
  Litros   : Double;
  SegsAtras: Int64;
  SegsStr  : string;
begin
  // Solo leemos el porcentaje del ESP32
  NivelPct := AJSON.GetValue<Double>('nivel_pct', 0);

  // Calcular litros en la app
  Litros := FCapacidadTanque * (NivelPct / 100.0);

  // Tiempo desde última lectura
  SegsAtras := SecondsBetween(Now, AReceivedAt);

  if SegsAtras < 60 then
    SegsStr := 'Hace ' + IntToStr(SegsAtras) + 's'
  else if SegsAtras < 3600 then
    SegsStr := 'Hace ' + IntToStr(SegsAtras div 60) + 'm'
  else
    SegsStr := '>1 hora';

  // Log
  AddLogEntry(AJSON.ToJSON, AReceivedAt);

  // UI principal
  lblPercent.Text := FormatFloat('0.#', NivelPct) + '%';
  lblVolume.Text  := FormatFloat('#,##0.# L', Litros);

  SetWaterLevel(NivelPct);

  lblMetVal4.Text := SegsStr;

  // Datos crudos (simplificados)
  lblRawVal1.Text := FormatFloat('0.0', NivelPct) + ' %';
  lblRawVal2.Text := FormatFloat('0.0', Litros)   + ' L';
  lblRawVal3.Text := FormatFloat('0.0', FCapacidadTanque) + ' L';

  // Ya no usamos estos (puedes dejarlos en "--" o eliminarlos)
  lblRawVal4.Text := '--';
  lblRawVal5.Text := '--';

  lblRawVal6.Text := FormatDateTime('hh:nn:ss', AReceivedAt);
end;

function TfrmMain.URL_ESP32(const AEndpoint: string): string;
begin
  Result := 'http://nivelagua.local/data';
end;

// ================================================================
// POLLING DEL SENSOR
// ================================================================

procedure TfrmMain.PollSensor(Sender: TObject);
var
  Http     : THTTPClient;
  Response : IHTTPResponse;
  JVal     : TJSONValue;
  RecAt    : TDateTime;
  URL      : string;
begin
  URL := 'http://nivelagua.local/data';

  Http := THTTPClient.Create;
  try
    Http.ConnectionTimeout := 5000;
    Http.ResponseTimeout   := 5000;

    try
      Response := Http.Get(URL);
      RecAt := Now;

      if Response.StatusCode = 200 then
      begin
        JVal := TJSONObject.ParseJSONValue(Response.ContentAsString);

        try
          if JVal is TJSONObject then
          begin
            FLastUpdate := RecAt;
            FMostroOffline := False;

            SetOnlineStatus(True);

            UpdateUI(TJSONObject(JVal), RecAt);
          end
          else
          begin
            SetOnlineStatus(False);
          end;
        finally
          JVal.Free;
        end;
      end
      else
      begin
        SetOnlineStatus(False);

        if not FMostroOffline then
        begin
          FMostroOffline := True;

          ShowMessage(
            'El servidor respondió con el código HTTP: ' +
            IntToStr(Response.StatusCode) + sLineBreak + sLineBreak +
            'URL:' + sLineBreak +
            URL
          );
        end;
      end;

    except

      on E: ENetHTTPClientException do
      begin
        SetOnlineStatus(False);

        if not FMostroOffline then
        begin
          FMostroOffline := True;

          ShowMessage(
            'No se pudo conectar con el ESP32.' + sLineBreak + sLineBreak +
            'Verifica que el celular esté conectado a la misma red.' +
            sLineBreak + sLineBreak +
            'URL:' + sLineBreak +
            URL
          );
        end;
      end;

      on E: Exception do
      begin
        SetOnlineStatus(False);

        if not FMostroOffline then
        begin
          FMostroOffline := True;

          ShowMessage(
            'Error al consultar el sensor.' + sLineBreak + sLineBreak +
            E.Message + sLineBreak + sLineBreak +
            'URL:' + sLineBreak +
            URL
          );
        end;
      end;

    end;

  finally
    Http.Free;
  end;
end;

// ================================================================
// POST /config
// ================================================================

procedure TfrmMain.PostConfig(ACapacidad: Single);
var
  Http    : THTTPClient;
  Body    : TStringStream;
  JsonBody: string;
begin
  JsonBody := Format('{"capacidad_L":%.1f}', [ACapacidad], FUS);

  Http := THTTPClient.Create;
  Body := TStringStream.Create(JsonBody, TEncoding.UTF8);
  try
    try
      Http.Post(
        URL_ESP32('/config'),
        Body,
        nil,
        [TNameValuePair.Create('Content-Type', 'application/json')]
      );
    except
      on E: Exception do
        ShowMessage('No se pudo enviar la configuración: ' + E.Message);
    end;
  finally
    Body.Free;
    Http.Free;
  end;
end;

procedure TfrmMain.PostConfigCompleta(ACapacidad, AVoltajeMax: Single);
var
  Http    : THTTPClient;
  Body    : TStringStream;
  Response: IHTTPResponse;
  JsonBody: string;
begin
  JsonBody := Format('{"capacidad_L":%.1f,"voltaje_max":%.3f}',
                     [ACapacidad, AVoltajeMax], FUS);
  Http := THTTPClient.Create;
  Body := TStringStream.Create(JsonBody, TEncoding.UTF8);
  try
    try
      Response := Http.Post(URL_ESP32('/config'), Body, nil,
                            [TNameValuePair.Create('Content-Type', 'application/json')]);
      if Response.StatusCode = 200 then
        ShowMessage('Configuracion enviada al ESP32 correctamente.')
      else
        ShowMessage('El ESP32 respondio con error: ' + IntToStr(Response.StatusCode));
    except
      on E: Exception do
        ShowMessage('No se pudo enviar la configuracion al ESP32: ' + E.Message);
    end;
  finally
    Body.Free;
    Http.Free;
  end;
end;

// ================================================================
// CALIBRACION
// ================================================================

procedure TfrmMain.CalibrateFullTank;
var
  Http      : THTTPClient;
  EmptyBody : TStringStream;
  Response  : IHTTPResponse;
  JVal      : TJSONValue;
  VoltMax   : Double;
begin
  Http      := THTTPClient.Create;
  EmptyBody := TStringStream.Create('', TEncoding.UTF8);

  try
    try
      Response := Http.Post(
        URL_ESP32('/calibrar'),
        EmptyBody,
        nil,
        [TNameValuePair.Create('Content-Type', 'application/json')]
      );

      if Response.StatusCode = 200 then
      begin
        JVal := TJSONObject.ParseJSONValue(Response.ContentAsString);
        try
          VoltMax := 0;

          if JVal is TJSONObject then
            VoltMax := TJSONObject(JVal).GetValue<Double>('voltaje_max_calibrado', 0);

          if VoltMax > 0 then
          begin
            FUltimoVoltajeMax := VoltMax;

            TDialogServiceAsync.MessageDialog(
              Format('Calibracion guardada.'#13#10 +
                     'Voltaje maximo: %.3f V', [VoltMax], FUS),
              TMsgDlgType.mtInformation,
              [TMsgDlgBtn.mbOK],
              TMsgDlgBtn.mbOK,
              0,
              nil
            );
          end
          else
          begin
            TDialogServiceAsync.MessageDialog(
              'El ESP32 respondio, pero no regreso un voltaje maximo valido.',
              TMsgDlgType.mtWarning,
              [TMsgDlgBtn.mbOK],
              TMsgDlgBtn.mbOK,
              0,
              nil
            );
          end;

        finally
          JVal.Free;
        end;
      end
      else
      begin
        TDialogServiceAsync.MessageDialog(
          'Error al calibrar. Asegurate de que el tanque este lleno.'#13#10 +
          'Codigo HTTP: ' + IntToStr(Response.StatusCode),
          TMsgDlgType.mtWarning,
          [TMsgDlgBtn.mbOK],
          TMsgDlgBtn.mbOK,
          0,
          nil
        );
      end;

    except
      on E: Exception do
      begin
        TDialogServiceAsync.MessageDialog(
          'Sin conexion con el sensor: ' + E.Message,
          TMsgDlgType.mtError,
          [TMsgDlgBtn.mbOK],
          TMsgDlgBtn.mbOK,
          0,
          nil
        );
      end;
    end;

  finally
    EmptyBody.Free;
    Http.Free;
  end;
end;

procedure TfrmMain.btnCalibrarClick(Sender: TObject);
begin
  TDialogServiceAsync.MessageDialog(
    'El tanque esta completamente lleno?' + sLineBreak +
    'El sistema leera y guardara el voltaje maximo ahora.',
    TMsgDlgType.mtConfirmation,
    [TMsgDlgBtn.mbYes, TMsgDlgBtn.mbNo],
    TMsgDlgBtn.mbNo,
    0,
    procedure(const AResult: TModalResult)
    begin
      if AResult = mrYes then
      begin
        CalibrateFullTank;
      end;
    end
  );
end;

// ================================================================
// LOG
// ================================================================

procedure TfrmMain.AddLogEntry(const ARawJSON: string; ATime: TDateTime);
var
  Linea : string;
  Writer: TStreamWriter;
begin
  Linea := FormatDateTime('yyyy-mm-dd hh:nn:ss', ATime) + ' | ' + ARawJSON;
  try
    Writer := TStreamWriter.Create(FLogPath, True, TEncoding.UTF8);
    try
      Writer.WriteLine(Linea);
    finally
      Writer.Free;
    end;
  except
  end;
  memLOG.Lines.Add(Linea);
  memLOG.GoToTextEnd;
end;

// ================================================================
// MODAL DE CONFIGURACION
// ================================================================

procedure TfrmMain.btnConfigClick(Sender: TObject);
begin
  animBtnPress.Start;
  rectOverlay.Visible := True;
  animOverlay.Start;
  animModalIn.Start;
end;

procedure TfrmMain.btnCancelarClick(Sender: TObject);
begin
  rectOverlay.Visible := False;
end;

procedure TfrmMain.rectOverlayClick(Sender: TObject);
begin
  rectOverlay.Visible := False;
end;

procedure TfrmMain.btnGuardarClick(Sender: TObject);
var
  Cap: Double;
  TextoCap: string;
begin
  TextoCap := StringReplace(editCapacidad.Text, ',', '.', [rfReplaceAll]);

  Cap := StrToFloatDef(TextoCap, 0, FUS);

  if Cap < 10 then
  begin
    TDialogServiceAsync.MessageDialog(
      'Ingresa una capacidad válida (mínimo 10 litros).',
      TMsgDlgType.mtWarning,
      [TMsgDlgBtn.mbOK],
      TMsgDlgBtn.mbOK,
      0,
      nil
    );
    Exit;
  end;

  FCapacidadTanque := Cap;

  GuardarCapacidadEnIni(Cap);

  rectOverlay.Visible := False;

  ShowMessage('Capacidad guardada correctamente.');
end;

// ================================================================
// MODAL DE PERFILES
// ================================================================

procedure TfrmMain.btnPerfilesGuardadosClick(Sender: TObject);
begin
  CargarPerfilesDesdeIni;
  rectPerfiles.Visible := True;
  animPerfiles.Start;
  animModalPerfIn.Start;
end;

procedure TfrmMain.rectPerfilesClick(Sender: TObject);
begin
  rectPerfiles.Visible := False;
end;

procedure TfrmMain.btnCancelar1Click(Sender: TObject);
begin
  rectPerfiles.Visible := False;
end;

procedure TfrmMain.btnAceptarClick(Sender: TObject);
var
  Slot: Integer;
begin
  Slot := SlotRadioSeleccionado;
  if Slot = 0 then
    ShowMessage('Selecciona un perfil.')
  else
    UsarPerfil(Slot);
end;

end.
