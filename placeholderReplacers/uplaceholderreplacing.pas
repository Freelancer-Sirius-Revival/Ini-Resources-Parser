unit UPlaceholderReplacing;

{$mode ObjFPC}{$H+}

interface

uses
  Classes,
  SysUtils;

procedure ReplaceResourcePlaceholders(const FLDataPath: String; const FileStrings: TStringList; const FileStringsLineNumber: ValSInt; const Resource: TStringList);

implementation

uses
  UBlockParsing,
  UPlaceholderReplacerCommons,
  UPowerPlaceholders,
  UEnginePlaceholders,
  URepairPlaceholders,
  UScannerPlaceholders,
  UTractorPlaceholders,
  UCloakingDevicePlaceholders,
  UArmorPlaceholders,
  UCommodityPlaceholders,
  UThrusterPlaceholders,
  UShieldGeneratorPlaceholders,
  UCounterMeasureDropperPlaceholders,
  UCounterMeasureFlarePlaceholders,
  UMineDropperPlaceholders,
  UMinePlaceholders,
  UGunPlaceholders,
  UMunitionPlaceholders,
  UShipPlaceholders;

procedure ReplacePlaceholders(const FLDataPath: String; const FileStrings: TStringList; const FileStringsLineNumber: ValSInt; const Resource: TStringList; const PlaceholderReplacers: TPlaceholderReplacerArray);
var
  BlockLineNumber: ValSInt;
  BlockEndLineNumber: ValSInt;
  ResourceLineNumber: ValSInt;
  PlaceholderReplacer: TPlaceholderReplacer;
begin
  BlockLineNumber := FindBlockBegin(FileStrings, FileStringsLineNumber);
  if BlockLineNumber < 0 then
    Exit;

  BlockEndLineNumber := FindBlockEnd(FileStrings, FileStringsLineNumber);

  for ResourceLineNumber := 0 to Resource.Count - 1 do
    for PlaceholderReplacer in PlaceholderReplacers do
      if Resource.Strings[ResourceLineNumber].Contains(PlaceholderReplacer.Placeholder) then
        Resource.Strings[ResourceLineNumber] := Resource.Strings[ResourceLineNumber].Replace(PlaceholderReplacer.Placeholder, PlaceholderReplacer.Replacer(FLDataPath, FileStrings, BlockLineNumber + 1, BlockEndLineNumber));
end;

procedure ReplaceResourcePlaceholders(const FLDataPath: String; const FileStrings: TStringList; const FileStringsLineNumber: ValSInt; const Resource: TStringList);
var
  BlockType: String;
begin
  BlockType := FindBlockType(FileStrings, FileStringsLineNumber).Trim.ToLower;
  case BlockType of
    'engine': ReplacePlaceholders(FLDataPath, FileStrings, FileStringsLineNumber, Resource, GetEnginePlaceholderReplacers);
    'power': ReplacePlaceholders(FLDataPath, FileStrings, FileStringsLineNumber, Resource, GetPowerPlaceholderReplacers);
    'repairkit': ReplacePlaceholders(FLDataPath, FileStrings, FileStringsLineNumber, Resource, GetRepairPlaceholderReplacers);
    'shieldbattery': ReplacePlaceholders(FLDataPath, FileStrings, FileStringsLineNumber, Resource, GetRepairPlaceholderReplacers);
    'scanner': ReplacePlaceholders(FLDataPath, FileStrings, FileStringsLineNumber, Resource, GetScannerPlaceholderReplacers);
    'tractor': ReplacePlaceholders(FLDataPath, FileStrings, FileStringsLineNumber, Resource, GetTractorPlaceholderReplacers);
    'cloakingdevice': ReplacePlaceholders(FLDataPath, FileStrings, FileStringsLineNumber, Resource, GetCloakingDevicePlaceholderReplacers);
    'armor': ReplacePlaceholders(FLDataPath, FileStrings, FileStringsLineNumber, Resource, GetArmorPlaceholderReplacers);
    'commodity': ReplacePlaceholders(FLDataPath, FileStrings, FileStringsLineNumber, Resource, GetCommodityPlaceholderReplacers);
    'thruster': ReplacePlaceholders(FLDataPath, FileStrings, FileStringsLineNumber, Resource, GetThrusterPlaceholderReplacers);
    'shieldgenerator': ReplacePlaceholders(FLDataPath, FileStrings, FileStringsLineNumber, Resource, GetShieldGeneratorPlaceholderReplacers);
    'countermeasuredropper': ReplacePlaceholders(FLDataPath, FileStrings, FileStringsLineNumber, Resource, GetCounterMeasureDropperPlaceholderReplacers);
    'countermeasure': ReplacePlaceholders(FLDataPath, FileStrings, FileStringsLineNumber, Resource, GetCounterMeasureFlarePlaceholderReplacers);
    'minedropper': ReplacePlaceholders(FLDataPath, FileStrings, FileStringsLineNumber, Resource, GetMineDropperPlaceholderReplacers);
    'mine': ReplacePlaceholders(FLDataPath, FileStrings, FileStringsLineNumber, Resource, GetMinePlaceholderReplacers);
    'gun': ReplacePlaceholders(FLDataPath, FileStrings, FileStringsLineNumber, Resource, GetGunPlaceholderReplacers);
    'munition': ReplacePlaceholders(FLDataPath, FileStrings, FileStringsLineNumber, Resource, GetMunitionPlaceholderReplacers);
    'ship': ReplacePlaceholders(FLDataPath, FileStrings, FileStringsLineNumber, Resource, GetShipPlaceholderReplacers);
  end;
end;

end.
