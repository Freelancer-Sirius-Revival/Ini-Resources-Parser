unit UShieldGeneratorPlaceholders;

{$mode ObjFPC}{$H+}

interface

uses
  Classes,
  SysUtils,
  UPlaceholderReplacerCommons;

function GetShieldGeneratorPlaceholderReplacers: TPlaceholderReplacerArray;
function GetShieldClassHandle(const ShieldHardpointType: String): String;

implementation

uses
  UBlockParsing;

function GetShieldClassHandle(const ShieldHardpointType: String): String;
begin
  case ShieldHardpointType.ToLower of
    'hp_fighter_shield_special_1': Result := 'L';
    'hp_fighter_shield_special_2': Result := 'M';
    'hp_fighter_shield_special_3': Result := 'H';
    'hp_freighter_shield_special_1': Result := 'X';
    else
      Result := '';
  end;
end;

function ShortClassReplacer(const FLDataPath: String; const FileStrings: TStrings; const BlockBeginLineNumber: ValSInt; const BlockEndLineNumber: ValSInt): String;
begin
  Result := GetShieldClassHandle(FindKeyValue(FileStrings, BlockBeginLineNumber, BlockEndLineNumber, 'hp_type'));
end;

function LongClassReplacer(const FLDataPath: String; const FileStrings: TStrings; const BlockBeginLineNumber: ValSInt; const BlockEndLineNumber: ValSInt): String;
begin
  case FindKeyValue(FileStrings, BlockBeginLineNumber, BlockEndLineNumber, 'hp_type') of
    'hp_fighter_shield_special_1': Result := 'Light';
    'hp_fighter_shield_special_2': Result := 'Medium';
    'hp_fighter_shield_special_3': Result := 'Heavy';
    'hp_freighter_shield_special_1': Result := 'Super Heavy';
    else
      Result := '';
  end;
end;

function RegenerationReplacer(const FLDataPath: String; const FileStrings: TStrings; const BlockBeginLineNumber: ValSInt; const BlockEndLineNumber: ValSInt): String;
begin
  Result := ParseFloatStringToNumberString(FindKeyValue(FileStrings, BlockBeginLineNumber, BlockEndLineNumber, 'regeneration_rate'));
end;

function CapacityReplacer(const FLDataPath: String; const FileStrings: TStrings; const BlockBeginLineNumber: ValSInt; const BlockEndLineNumber: ValSInt): String;
begin
  Result := ParseFloatStringToNumberString(FindKeyValue(FileStrings, BlockBeginLineNumber, BlockEndLineNumber, 'max_capacity'));
end;

function EffectiveCapacityReplacer(const FLDataPath: String; const FileStrings: TStrings; const BlockBeginLineNumber: ValSInt; const BlockEndLineNumber: ValSInt): String;
var
  Threshold: Single;
  Capacity: Single;
begin    
  Result := '';
  if TryStrToFloat(FindKeyValue(FileStrings, BlockBeginLineNumber, BlockEndLineNumber, 'offline_threshold'), Threshold) and
     TryStrToFloat(FindKeyValue(FileStrings, BlockBeginLineNumber, BlockEndLineNumber, 'max_capacity'), Capacity) then
  begin
    Result := (Capacity * (1 - Threshold)).ToString(TFloatFormat.ffNumber, 0, 2).TrimRight('0').TrimRight('.');
  end;
end;

function ConstantPowerUsageReplacer(const FLDataPath: String; const FileStrings: TStrings; const BlockBeginLineNumber: ValSInt; const BlockEndLineNumber: ValSInt): String;
begin
  Result := ParseFloatStringToNumberString(FindKeyValue(FileStrings, BlockBeginLineNumber, BlockEndLineNumber, 'constant_power_draw'));
end;

function RebuildTimeReplacer(const FLDataPath: String; const FileStrings: TStrings; const BlockBeginLineNumber: ValSInt; const BlockEndLineNumber: ValSInt): String;
begin
  Result := ParseFloatStringToNumberString(FindKeyValue(FileStrings, BlockBeginLineNumber, BlockEndLineNumber, 'offline_rebuild_time'));
end;

function RebuildThresholdReplacer(const FLDataPath: String; const FileStrings: TStrings; const BlockBeginLineNumber: ValSInt; const BlockEndLineNumber: ValSInt): String;
var
  Threshold: String;
  ParsedThreshold: Single;
begin
  Result := '';
  Threshold := FindKeyValue(FileStrings, BlockBeginLineNumber, BlockEndLineNumber, 'offline_threshold');
  if TryStrToFloat(Threshold, ParsedThreshold) then
    Result := ParseFloatStringToNumberString((ParsedThreshold * 100).ToString);
end;

function RebuildPowerUsageReplacer(const FLDataPath: String; const FileStrings: TStrings; const BlockBeginLineNumber: ValSInt; const BlockEndLineNumber: ValSInt): String;
begin
  Result := ParseFloatStringToNumberString(FindKeyValue(FileStrings, BlockBeginLineNumber, BlockEndLineNumber, 'rebuild_power_draw'));
end;

function TypeReplacer(const FLDataPath: String; const FileStrings: TStrings; const BlockBeginLineNumber: ValSInt; const BlockEndLineNumber: ValSInt): String;
begin
  case FindKeyValue(FileStrings, BlockBeginLineNumber, BlockEndLineNumber, 'shield_type') of
    's_molecular': Result := 'Molecular';
    's_graviton': Result := 'Graviton';
    's_positron': Result := 'Positron';
    's_neutrino': Result := 'Neutrino';
    else
      Result := '';
  end;
end;

function GetShieldGeneratorPlaceholderReplacers: TPlaceholderReplacerArray;
begin
  Result := nil;
  SetLength(Result, 13);

  Result[0].Placeholder := '$classLong';
  Result[0].Replacer := @LongClassReplacer;

  Result[1].Placeholder := '$class';
  Result[1].Replacer := @ShortClassReplacer;

  Result[2].Placeholder := '$regeneration';
  Result[2].Replacer := @RegenerationReplacer;

  Result[3].Placeholder := '$capacity';
  Result[3].Replacer := @CapacityReplacer;

  Result[4].Placeholder := '$effectiveCapacity';
  Result[4].Replacer := @EffectiveCapacityReplacer;

  Result[5].Placeholder := '$constantPowerUsage';
  Result[5].Replacer := @ConstantPowerUsageReplacer;

  Result[6].Placeholder := '$rebuildTime';
  Result[6].Replacer := @RebuildTimeReplacer;

  Result[7].Placeholder := '$rebuildPowerUsage';
  Result[7].Replacer := @RebuildPowerUsageReplacer;

  Result[8].Placeholder := '$type';
  Result[8].Replacer := @TypeReplacer;

  Result[9] := GetHitpointsReplacer;
  Result[10] := GetExplosionHitpointsReplacer;
  Result[11] := GetMassReplacer;
  Result[12] := GetVolumeReplacer;
end;

end.
