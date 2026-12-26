/// Plantillas de cartas de reclamo con su fundamento automático en la Ley N.º 842.
class LetterTemplate {
  const LetterTemplate({
    required this.id,
    required this.label,
    required this.shortTitle,
    required this.subject,
    required this.subtitle,
    required this.recipientHint,
    required this.referenceLabel,
    required this.referenceHint,
    required this.descriptionHint,
    required this.requestHint,
    required this.defaultRequest,
    required this.legalArticles,
    required this.legalSummary,
  });

  final String id;

  /// Etiqueta corta para el selector de plantilla.
  final String label;

  /// Título usado en borradores y archivos PDF.
  final String shortTitle;

  /// Asunto formal de la carta.
  final String subject;
  final String subtitle;
  final String recipientHint;
  final String referenceLabel;
  final String referenceHint;
  final String descriptionHint;
  final String requestHint;

  /// Solicitud sugerida que se precarga al elegir la plantilla.
  final String defaultRequest;

  final List<int> legalArticles;

  /// Explicación breve del fundamento legal específico de la plantilla.
  final String legalSummary;

  /// Cita legal completa generada automáticamente.
  String get legalCitation {
    final list = formatArticleList(legalArticles);
    final noun = legalArticles.length == 1 ? 'artículo' : 'artículos';
    return 'Ley N.º 842, Ley de Protección de los Derechos de las Personas Consumidoras '
        'y Usuarias (Texto consolidado, La Gaceta N.º 137 del 26 de julio de 2022), '
        '$noun $list. $legalSummary';
  }
}

/// «6, 9, 10 y 84».
String formatArticleList(List<int> numbers) {
  if (numbers.isEmpty) return '';
  if (numbers.length == 1) return '${numbers.first}';
  final head = numbers.sublist(0, numbers.length - 1).join(', ');
  return '$head y ${numbers.last}';
}

const List<LetterTemplate> kLetterTemplates = [
  LetterTemplate(
    id: 'energia',
    label: 'Energía eléctrica',
    shortTitle: 'Reclamo de energía eléctrica',
    subject: 'RECLAMO FORMAL POR EL SERVICIO DE ENERGÍA ELÉCTRICA',
    subtitle: 'Cobros excesivos, cortes o fallas en el suministro',
    recipientHint: 'Ej.: empresa distribuidora de energía eléctrica de tu zona',
    referenceLabel: 'N.º de contrato, medidor o recibo',
    referenceHint: 'Ej.: contrato 123456 / medidor 987654',
    descriptionHint: 'Describe el problema: cobro excesivo, corte injustificado, medidor dañado, '
        'lectura incorrecta, fechas y montos involucrados.',
    requestHint: '¿Qué solicitas? Revisión del cobro, reposición del servicio, devolución, etc.',
    defaultRequest: 'Se revise y corrija la facturación reclamada, se restablezca la prestación '
        'del servicio si corresponde y se me acredite o devuelva cualquier monto cobrado en exceso, '
        'entregándome constancia escrita de la respuesta.',
    legalArticles: [6, 9, 10, 22, 24, 26, 84, 100],
    legalSummary: 'El artículo 6 reconoce los derechos de las personas consumidoras y usuarias; '
        'el artículo 9 establece las obligaciones de las personas proveedoras; los artículos 22 y 24 '
        'regulan la información y las exigencias de precio; el artículo 26 obliga a cumplir las condiciones '
        'ofrecidas; el artículo 84 se refiere a los servicios básicos, incluido el suministro de energía '
        'eléctrica; y el artículo 100 regula el reclamo escrito ante la persona proveedora, con un plazo '
        'de treinta (30) días hábiles para presentarlo y diez (10) días hábiles para resolverlo.',
  ),
  LetterTemplate(
    id: 'agua',
    label: 'Agua potable',
    shortTitle: 'Reclamo de agua potable y alcantarillado',
    subject: 'RECLAMO FORMAL POR EL SERVICIO DE AGUA POTABLE Y ALCANTARILLADO',
    subtitle: 'Cortes, cobros indebidos, fugas o falta de servicio',
    recipientHint: 'Ej.: ENACAL o la empresa prestadora de agua de tu municipio',
    referenceLabel: 'N.º de contrato, NIS, medidor o recibo',
    referenceHint: 'Ej.: NIS 1234567 / medidor 45678',
    descriptionHint: 'Explica el problema: cobro excesivo, corte injustificado, fuga, medidor dañado, '
        'lectura incorrecta, falta de servicio, fechas y montos.',
    requestHint: '¿Qué solicitas? Revisión de facturación, reparación, reposición del servicio, etc.',
    defaultRequest: 'Se revise y corrija la facturación reclamada, se repare la fuga o daño si '
        'corresponde, se restablezca el servicio y se me acredite o devuelva cualquier monto cobrado '
        'en exceso, entregándome constancia escrita de la respuesta.',
    legalArticles: [6, 9, 10, 22, 24, 26, 84, 100],
    legalSummary: 'El artículo 6 reconoce los derechos de las personas consumidoras y usuarias; '
        'el artículo 9 establece las obligaciones de las personas proveedoras; los artículos 22 y 24 '
        'regulan la información y las exigencias de precio; el artículo 26 obliga a cumplir las condiciones '
        'ofrecidas; el artículo 84 se refiere a los servicios básicos de agua potable y alcantarillado '
        'sanitario; y el artículo 100 regula el reclamo escrito ante la persona proveedora, con un plazo '
        'de treinta (30) días hábiles para presentarlo y diez (10) días hábiles para resolverlo.',
  ),
  LetterTemplate(
    id: 'telecom',
    label: 'Telecomunicaciones',
    shortTitle: 'Reclamo de telecomunicaciones',
    subject: 'RECLAMO FORMAL POR SERVICIO DE TELECOMUNICACIONES',
    subtitle: 'Telefonía, internet o televisión por cable',
    recipientHint: 'Ej.: empresa de telefonía, internet o televisión por cable',
    referenceLabel: 'N.º de contrato, línea o factura',
    referenceHint: 'Ej.: línea 8888 8888 / contrato 123456',
    descriptionHint: 'Describe la falla o el cobro: servicio deficiente, cargos no contratados, '
        'cobros por servicios no prestados, fechas y montos.',
    requestHint: '¿Qué solicitas? Ajuste del cobro, reparación del servicio, baja sin penalización, etc.',
    defaultRequest: 'Se revise y corrija la facturación reclamada, se repare la falla del servicio, '
        'se me acredite o devuelva cualquier monto cobrado en exceso y, de corresponder, se gestione '
        'la baja del servicio sin penalización, entregándome constancia escrita de la respuesta.',
    legalArticles: [6, 9, 10, 22, 26, 37, 38, 84, 100],
    legalSummary: 'Los artículos 6 y 9 reconocen los derechos de las personas consumidoras y usuarias '
        'y las obligaciones de las personas proveedoras; los artículos 22 y 26 regulan la información y '
        'el cumplimiento de las condiciones ofrecidas; el artículo 37 regula las cláusulas abusivas; el '
        'artículo 38 permite finalizar anticipadamente los contratos de telefonía celular, internet o '
        'televisión por cable sin cobro de penalización ni pagos futuros por consumo de los meses '
        'faltantes; el artículo 84 se refiere a los servicios básicos; y el artículo 100 regula el reclamo '
        'escrito ante la persona proveedora, con plazos de treinta (30) y diez (10) días hábiles.',
  ),
  LetterTemplate(
    id: 'producto',
    label: 'Producto / garantía',
    shortTitle: 'Reclamo de garantía de producto',
    subject: 'RECLAMO FORMAL POR GARANTÍA DE PRODUCTO',
    subtitle: 'Producto defectuoso, garantía o devolución',
    recipientHint: 'Ej.: establecimiento comercial, importador o fabricante',
    referenceLabel: 'N.º de factura, garantía o serie del producto',
    referenceHint: 'Ej.: factura 001-000123 / serie ABC12345',
    descriptionHint: 'Describe el producto, la falla, cuándo apareció, si fue enviado a reparación '
        'y qué respuesta has recibido del proveedor.',
    requestHint: '¿Qué solicitas? Reparación sin costo, reposición del producto o devolución del dinero.',
    defaultRequest: 'Se repare el producto sin costo dentro del plazo de ley o, de no ser posible, '
        'se reponga por otro de iguales características o se me devuelva la suma pagada, entregándome '
        'constancia escrita de la respuesta.',
    legalArticles: [6, 9, 10, 39, 40, 41, 45, 100],
    legalSummary: 'El artículo 39 regula la garantía y la responsabilidad de la persona proveedora; el '
        'artículo 40 exige que los términos y condiciones de la garantía consten por escrito; el artículo '
        '41 ordena prestar la reparación cubierta por la garantía sin costo adicional dentro de un plazo '
        'máximo de treinta (30) días calendario; el artículo 45 dispone que los bienes con garantía '
        'vigente que no funcionen de forma idónea sean reparados o, de no ser posible, repuestos por otro '
        'de iguales características o devuelta la suma pagada; y el artículo 100 regula el reclamo escrito '
        'ante la persona proveedora.',
  ),
  LetterTemplate(
    id: 'financiero',
    label: 'Tarjeta / préstamo',
    shortTitle: 'Reclamo financiero',
    subject: 'RECLAMO FORMAL POR SERVICIO FINANCIERO',
    subtitle: 'Tarjetas, préstamos, cargos no reconocidos o cláusulas',
    recipientHint: 'Ej.: banco, financiera o emisora de tarjeta de crédito',
    referenceLabel: 'N.º de contrato, tarjeta o préstamo',
    referenceHint: 'Ej.: tarjeta ****1234 / préstamo 123456',
    descriptionHint: 'Explica el cargo no reconocido, la cláusula abusiva, el cobro indebido, '
        'la negativa de información o el cálculo incorrecto. Indica fechas y montos.',
    requestHint: '¿Qué solicitas? Reversión del cargo, corrección, información completa, etc.',
    defaultRequest: 'Se revise y corrija el estado de cuenta o contrato, se reversen los cargos no '
        'reconocidos o indebidos, se recalcule el saldo y se me entregue información completa y escrita '
        'sobre lo reclamado, entregándome constancia escrita de la respuesta.',
    legalArticles: [6, 53, 54, 57, 61, 62, 64, 66, 68, 70, 71],
    legalSummary: 'El artículo 54 reconoce los derechos de las personas usuarias de servicios '
        'financieros; el artículo 57 crea la Dirección de Atención a las Personas Usuarias de Servicios '
        'Financieros de la SIBOIF; los artículos 61 y 62 regulan la información previa y la entrega del '
        'contrato; el artículo 64 regula las cláusulas abusivas; el artículo 66 regula el uso de las '
        'tarjetas; el artículo 68 reconoce el derecho al pago anticipado y cancelación de crédito de '
        'consumo sin penalidad; el artículo 70 regula la información después de celebrado el contrato; '
        'y el artículo 71 regula los procedimientos de reclamos y denuncias ante la SIBOIF.',
  ),
  LetterTemplate(
    id: 'general',
    label: 'General',
    shortTitle: 'Reclamo general',
    subject: 'RECLAMO FORMAL POR INCUMPLIMIENTO EN RELACIÓN DE CONSUMO',
    subtitle: 'Comercio, publicidad engañosa, precios u otros servicios',
    recipientHint: 'Ej.: establecimiento, tienda o persona proveedora',
    referenceLabel: 'N.º de factura, contrato o referencia',
    referenceHint: 'Ej.: factura 001-000123 / promoción',
    descriptionHint: 'Describe el incumplimiento: publicidad engañosa, precio distinto al exhibido, '
        'promoción no respetada, incumplimiento de lo ofrecido, fechas y montos.',
    requestHint: '¿Qué solicitas? Respetar la oferta, devolución, cambio, reparación, etc.',
    defaultRequest: 'Se cumpla lo ofrecido en la publicidad o información transmitida, se corrija '
        'el precio o la prestación reclamada y se me resarza o devuelva cualquier monto cobrado en '
        'exceso, entregándome constancia escrita de la respuesta.',
    legalArticles: [6, 9, 10, 22, 24, 26, 30, 32, 100],
    legalSummary: 'El artículo 6 reconoce los derechos de las personas consumidoras y usuarias; los '
        'artículos 9 y 10 establecen las obligaciones y prohibiciones de las personas proveedoras; los '
        'artículos 22, 24 y 26 regulan la información veraz, las exigencias de precios y el cumplimiento '
        'de las condiciones ofrecidas; los artículos 30 y 32 regulan la publicidad engañosa y disponen '
        'que la persona proveedora debe probar la veracidad de sus afirmaciones; y el artículo 100 regula '
        'el reclamo escrito ante la persona proveedora.',
  ),
];

LetterTemplate templateById(String id) {
  return kLetterTemplates.firstWhere((template) => template.id == id, orElse: () => kLetterTemplates.last);
}
