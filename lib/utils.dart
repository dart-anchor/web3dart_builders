import 'package:code_builder/code_builder.dart' hide FunctionType;
import 'package:convert/convert.dart' show hex;
import 'package:web3dart/web3dart.dart';

const web3package = 'package:web3dart/web3dart.dart';
const walletPackage = 'package:wallet/wallet.dart';

TypeReference referType(String name, [String? uri]) {
  return TypeReference((b) => b
    ..symbol = name
    ..url = uri);
}

final dartInt = referType('int', 'dart:core');
final dartBool = referType('bool', 'dart:core');
final string = referType('String', 'dart:core');
final bigInt = referType('BigInt', 'dart:core');
final uint8List = referType('Uint8List', 'dart:typed_data');
final dynamicType = referType('dynamic', 'dart:core');
final listType = listify(dynamicType);

final web3Client = referType('Web3Client', web3package);
final ethereumAddress = referType('EthereumAddress', walletPackage);
final blockNum = referType('BlockNum', web3package);
final credentials = referType('Credentials', web3package);
final contractAbi = referType('ContractAbi', web3package);
final deployedContract = referType('DeployedContract', web3package);
final generatedContract = referType('GeneratedContract', web3package);
final transactionType = referType('Transaction', web3package);
final filterOptions = referType('FilterOptions', web3package);
final filterEvent = referType('FilterEvent', web3package);
final stateMutability = referType('StateMutability', web3package);

final mutabilities = {
  StateMutability.pure: stateMutability.property('pure'),
  StateMutability.view: stateMutability.property('view'),
  StateMutability.nonPayable: stateMutability.property('nonPayable'),
  StateMutability.payable: stateMutability.property('payable'),
};

final functionTypes = {
  ContractFunctionType.function:
      refer('ContractFunctionType.function', web3package),
  ContractFunctionType.fallback:
      refer('ContractFunctionType.fallback', web3package),
  ContractFunctionType.constructor:
      refer('ContractFunctionType.constructor', web3package),
};

Reference futurize(Reference r) {
  return TypeReference((b) => b
    ..symbol = 'Future'
    ..types.add(r));
}

Reference streamOf(Reference r) {
  return TypeReference((b) => b
    ..symbol = 'Stream'
    ..types.add(r));
}

TypeReference listify(Reference r) {
  return TypeReference((b) => b
    ..symbol = 'List'
    ..types.add(r));
}

Expression callSuper(List<Expression> args) {
  return refer('super')(args);
}

/// Functions
final funSendTransaction = refer('client.sendTransaction');
final funCall = refer('client.call');

/// Arguments
final argCredentials = refer('credentials');

final argContract = refer('self');
final argFunction = refer('function');
final argParams = refer('params');

final argPrivateKey = refer('privateKey');

final argContractAddress = refer('contractAddress');

extension AbiTypeToDart on AbiType {
  TypeReference toDart() {
    if (this is AddressType) {
      return ethereumAddress;
    } else if (this is UintType || this is IntType) {
      return bigInt;
    } else if (this is StringType) {
      return string;
    } else if (this is BoolType) {
      return dartBool;
    } else if (this is FixedBytes || this is DynamicBytes) {
      return uint8List;
    } else if (this is StringType) {
      return string;
    } else if (this is BaseArrayType) {
      return listify((this as BaseArrayType).type.toDart());
    } else {
      return dynamicType;
    }
  }

  TypeReference erasedDartType() {
    if (this is BaseArrayType) {
      return listType;
    } else {
      return toDart();
    }
  }
}

/// Converts the [bytes] given as a list of integers into a hexadecimal
/// representation.
///
/// If any of the bytes is outside of the range [0, 256], the method will throw.
/// The outcome of this function will prefix a 0 if it would otherwise not be
/// of even length. If [include0x] is set, it will prefix "0x" to the hexadecimal
/// representation. If [forcePadLength] is set, the hexadecimal representation
/// will be expanded with zeroes until the desired length is reached. The "0x"
/// prefix does not count for the length.
///
/// Copied from `package:web3dart`.
String bytesToHex(
  List<int> bytes, {
  bool include0x = false,
  int? forcePadLength,
  bool padToEvenLength = false,
}) {
  String encoded = hex.encode(bytes);

  if (forcePadLength != null) {
    assert(forcePadLength >= encoded.length);

    final padding = forcePadLength - encoded.length;
    encoded = ('0' * padding) + encoded;
  }

  if (padToEvenLength && encoded.length % 2 != 0) {
    encoded = '0$encoded';
  }

  return (include0x ? '0x' : '') + encoded;
}
