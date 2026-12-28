import '../data/tools/pdf_tool.dart';

abstract final class Routes {
  static const home = '/';
  static const favourites = '/favourites';
  static const tools = '/tools';
  static const settings = '/settings';
  static const privacy = '/privacy';
  static const search = '/search';
  static const reader = '/reader';

  /// Files made by the tools.
  static const outputs = '/outputs';
  static const toolPath = '/tool/:tool';

  static String tool(PdfTool tool) => '/tool/${tool.name}';

  /// The reader on a document the app already lists.
  static String document(int id) =>
      Uri(path: reader, queryParameters: {'id': '$id'}).toString();

  /// The reader on a file from the picker or another app.
  static String file(String uri) =>
      Uri(path: reader, queryParameters: {'uri': uri}).toString();
}
