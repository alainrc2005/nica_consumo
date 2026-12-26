import 'models/guide.dart';

/// Guías prácticas de reclamo que se siembran en `nicaconsumo_static.db`.
///
/// Todas están basadas en el texto consolidado de la Ley N.º 842 de Nicaragua
/// y en las instituciones competentes según la propia ley.
const List<Guide> kSeedGuides = [
  Guide(
    id: 'energia',
    topic: 'Energía eléctrica',
    claimTitle: 'Reclamo por cobros excesivos, cortes o fallas en el suministro eléctrico',
    summary: 'Qué hacer ante un recibo de luz elevado, un corte injustificado o fallas en el servicio eléctrico.',
    intro: 'El suministro de energía eléctrica es un servicio básico. Si tu recibo no coincide con tu '
        'consumo, sufres cortes sin explicación o el servicio es deficiente, la Ley N.º 842 te permite '
        'reclamar por escrito a la empresa distribuidora y, si no obtienes respuesta o no estás de acuerdo, '
        'acudir al ente regulador o a la DIPRODEC.',
    steps: [
      GuideStep(
        id: 'energia-1',
        text: 'Revisa tu factura y compara el consumo con los recibos de meses anteriores; anota las '
            'lecturas del medidor y las fechas.',
      ),
      GuideStep(
        id: 'energia-2',
        text: 'Toma fotografías del medidor, del recibo y de cualquier aviso de corte. Si hubo daños en '
            'alimentos o equipos, guarda la evidencia.',
      ),
      GuideStep(
        id: 'energia-3',
        text: 'Presenta un reclamo escrito ante la empresa distribuidora (en oficina o por sus medios '
            'oficiales) y pide copia sellada o número de gestión. Hazlo dentro de los 30 días hábiles '
            'siguientes a la factura o al servicio (art. 100).',
      ),
      GuideStep(
        id: 'energia-4',
        text: 'La empresa tiene 10 días hábiles para resolver tu reclamo por escrito (art. 100). Si no '
            'responde o la respuesta no te satisface, reclama ante el ente regulador (INE) o la DIPRODEC '
            'dentro de los 30 días hábiles siguientes (art. 100).',
      ),
      GuideStep(
        id: 'energia-5',
        text: 'Adjunta tu carta, la factura, las fotos y la respuesta de la empresa. Asiste a la audiencia '
            'de conciliación; si no hay acuerdo, la autoridad resuelve (arts. 104 y 111).',
      ),
      GuideStep(
        id: 'energia-6',
        text: 'Si la resolución ordena algo a la empresa y no lo cumple, solicita a la autoridad que remita '
            'la certificación a la Procuraduría General de la República para su ejecución (art. 111).',
      ),
    ],
    documents: [
      'Cédula de identidad (copia).',
      'Factura o recibo cuestionado y recibos anteriores para comparar.',
      'Fotografías del medidor, del aviso de corte o de los daños.',
      'Número de contrato, medidor o cliente.',
      'Carta de reclamo con copia sellada o número de reporte.',
    ],
    whereToClaim: [
      ClaimEntity(
        name: 'Empresa distribuidora de energía eléctrica',
        description: 'Es la primera instancia. Presenta el reclamo escrito en sus oficinas de atención al '
            'cliente o por los medios oficiales y exige constancia de recepción. Debe resolver en 10 días '
            'hábiles (art. 100).',
      ),
      ClaimEntity(
        name: 'INE — Instituto Nicaragüense de Energía',
        description: 'Ente regulador del sector eléctrico. Atiende reclamos en los que no hay respuesta o '
            'solución satisfactoria de la distribuidora y aplica la Ley 842 en el ámbito de su competencia '
            '(arts. 53 y 88).',
      ),
      ClaimEntity(
        name: 'DIPRODEC — MIFIC',
        description: 'Dirección General de Protección de los Derechos de las Personas Consumidoras y '
            'Usuarias. Puede conocer reclamos y denuncias por incumplimiento de la Ley 842 (arts. 88, 90 y 100).',
      ),
      ClaimEntity(
        name: 'Asociaciones de personas consumidoras',
        description: 'Pueden orientarte y acompañar tu reclamo (arts. 94 y 95).',
      ),
    ],
    tips: [
      'No dejes pasar los plazos: el reclamo ante la empresa es de 30 días hábiles desde la factura o el '
          'servicio (art. 100).',
      'Pide siempre constancia escrita o número de gestión; sin eso es difícil probar que reclamaste.',
      'Si recibes un aviso de corte por un cobro que disputas, reclama por escrito de inmediato y solicita '
          'que se revise tu caso antes de cualquier suspensión.',
      'Si el corte afectó alimentos perecederos u otros bienes, documenta con fotos, facturas y fechas '
          'para respaldar tu reclamación.',
    ],
    legalRefs: [6, 9, 10, 22, 24, 26, 84, 100, 104, 111],
    templateId: 'energia',
  ),
  Guide(
    id: 'agua',
    topic: 'Agua potable y alcantarillado',
    claimTitle: 'Reclamo por cortes, cobros indebidos, fugas o falta de agua',
    summary: 'Cómo reclamar por problemas en el servicio de agua potable y alcantarillado sanitario.',
    intro: 'El agua potable y el alcantarillado sanitario son servicios básicos esenciales. Si tienes un '
        'cobro que no corresponde, un corte sin causa justificada, una fuga, un medidor dañado o falta de '
        'servicio, puedes reclamar ante la empresa prestadora y luego ante el ente regulador o la DIPRODEC.',
    steps: [
      GuideStep(
        id: 'agua-1',
        text: 'Identifica el problema y reúne facturas, recibos, lecturas del medidor y fotos de la fuga o '
            'del daño.',
      ),
      GuideStep(
        id: 'agua-2',
        text: 'Revisa si el cobro corresponde a consumo real o estimado; compara con meses anteriores y '
            'verifica el número de NIS o contrato.',
      ),
      GuideStep(
        id: 'agua-3',
        text: 'Presenta reclamo escrito ante la empresa prestadora (ENACAL o la empresa municipal '
            'correspondiente) y solicita constancia. El plazo para reclamar ante el proveedor es de 30 días '
            'hábiles desde el recibo o el servicio (art. 100).',
      ),
      GuideStep(
        id: 'agua-4',
        text: 'La empresa debe responder por escrito en 10 días hábiles (art. 100). Si no lo hace o la '
            'respuesta no te satisface, presenta reclamo ante el ente regulador o la DIPRODEC dentro de los '
            '30 días hábiles siguientes (art. 100).',
      ),
      GuideStep(
        id: 'agua-5',
        text: 'Solicita inspección técnica cuando se trate de fuga, medidor dañado o lectura incorrecta, y '
            'pide que el resultado se consigne en acta.',
      ),
      GuideStep(
        id: 'agua-6',
        text: 'Si no hay acuerdo en la audiencia de conciliación, la autoridad emite resolución; si se ordena '
            'reparar el daño o devolver dinero, puedes pedir su ejecución (arts. 104 y 111).',
      ),
    ],
    documents: [
      'Cédula de identidad (copia).',
      'Facturas o recibos reclamados y de meses anteriores.',
      'Fotografías de la fuga, del medidor o del corte.',
      'Número de contrato o NIS.',
      'Solicitud o reporte previo y número de gestión, si lo tienes.',
    ],
    whereToClaim: [
      ClaimEntity(
        name: 'ENACAL o empresa prestadora local',
        description: 'Primera instancia para reportar fugas, cortes y reclamar cobros. Presenta reclamo '
            'escrito y pide constancia de recepción; debe resolver en 10 días hábiles (art. 100).',
      ),
      ClaimEntity(
        name: 'INAA — Instituto Nicaragüense de Acueductos y Alcantarillados',
        description: 'Ente regulador del sector de agua potable y alcantarillado sanitario. Atiende reclamos '
            'no resueltos por la empresa prestadora.',
      ),
      ClaimEntity(
        name: 'DIPRODEC — MIFIC',
        description: 'Órgano de aplicación de la Ley 842. Puede atender reclamos y denuncias por '
            'incumplimiento de la ley (arts. 88 y 100).',
      ),
      ClaimEntity(
        name: 'Alcaldía o autoridad municipal',
        description: 'En algunos municipios el servicio es prestado por una empresa o unidad municipal; '
            'también puede orientarte sobre la instancia competente.',
      ),
    ],
    tips: [
      'Si hay una fuga o un medidor dañado, repórtalo de inmediato y anota fecha, hora y nombre de quien '
          'te atiende.',
      'Guarda copia de todo reclamo escrito; una llamada sola no deja evidencia duradera.',
      'Pide que la revisión del medidor y de las lecturas quede por escrito y con número de acta o gestión.',
      'Si el servicio lleva varios días sin prestarse, reclama por escrito y documenta con fotos y avisos '
          'oficiales.',
    ],
    legalRefs: [6, 9, 10, 22, 24, 26, 84, 100, 104, 111],
    templateId: 'agua',
  ),
  Guide(
    id: 'telecom',
    topic: 'Telecomunicaciones',
    claimTitle: 'Reclamo por fallas, cobros indebidos o baja de telefonía, internet y cable',
    summary: 'Tus derechos ante cobros no contratados, fallas del servicio y cláusulas abusivas.',
    intro: 'La telefonía celular, el internet y la televisión por cable son servicios cada vez más '
        'necesarios. La Ley 842 te protege frente a cobros no contratados, publicidad engañosa, fallas '
        'prolongadas y cláusulas abusivas; además, puedes dar de baja estos servicios sin penalización por '
        'los meses faltantes.',
    steps: [
      GuideStep(
        id: 'telecom-1',
        text: 'Identifica el problema: cobros por servicios no contratados, fallas repetidas de internet o '
            'telefonía, cargos no informados o cláusulas abusivas.',
      ),
      GuideStep(
        id: 'telecom-2',
        text: 'Reúne contratos, facturas, capturas de pantalla, comprobantes de pago y registros de fechas '
            'y horas de las fallas.',
      ),
      GuideStep(
        id: 'telecom-3',
        text: 'Presenta reclamo escrito ante la operadora y pide número de gestión o copia sellada. El plazo '
            'es de 30 días hábiles desde el recibo o el servicio (art. 100).',
      ),
      GuideStep(
        id: 'telecom-4',
        text: 'La operadora debe resolver en 10 días hábiles (art. 100). Si no responde o no estás de '
            'acuerdo, acude a TELCOR o a la DIPRODEC dentro de los 30 días hábiles siguientes (art. 100).',
      ),
      GuideStep(
        id: 'telecom-5',
        text: 'Si deseas terminar el contrato de telefonía celular, internet o televisión por cable, '
            'solicítalo por escrito. La Ley ordena respetar tu decisión sin cobrar penalización por ello ni '
            'pagos futuros por consumo de los meses faltantes; solo se exige el cobro por el equipo '
            'utilizado cuando corresponda (art. 38).',
      ),
      GuideStep(
        id: 'telecom-6',
        text: 'Revisa que no se apliquen cláusulas abusivas; las que limitan tus derechos o imponen '
            'penalidades contrarias a la ley se tienen por no pactadas (art. 37).',
      ),
    ],
    documents: [
      'Cédula de identidad (copia).',
      'Contrato y facturas cuestionadas.',
      'Capturas de pantalla, correos o mensajes con la operadora.',
      'Registro de fallas: fechas, horas y duración.',
      'Solicitud de baja o de cancelación, con constancia si la tienes.',
    ],
    whereToClaim: [
      ClaimEntity(
        name: 'Operadora de telefonía, internet o cable',
        description: 'Primera instancia. Presenta el reclamo por escrito en atención al cliente y solicita '
            'constancia. Debe resolver en 10 días hábiles (art. 100).',
      ),
      ClaimEntity(
        name: 'TELCOR — Instituto Nicaragüense de Telecomunicaciones y Correos',
        description: 'Ente regulador del sector de telecomunicaciones. Conoce reclamos por servicios de '
            'telecomunicaciones cuando la operadora no da solución oportuna o satisfactoria.',
      ),
      ClaimEntity(
        name: 'DIPRODEC — MIFIC',
        description: 'Puede conocer reclamos y denuncias por infracciones a la Ley 842, incluidas '
            'publicidad engañosa y cláusulas abusivas (arts. 88, 90 y 100).',
      ),
    ],
    tips: [
      'Solicita siempre copia del contrato y de las condiciones del servicio; la información debe ser '
          'clara, veraz y completa (arts. 22 y 33).',
      'No aceptes cargos por servicios que no contrataste; pide el detalle escrito de cada concepto.',
      'La publicidad y las ofertas forman parte de las condiciones del servicio y deben cumplirse (art. 26).',
      'Si la operadora condiciona la baja al pago de meses futuros por consumo, cita el artículo 38 en tu '
          'reclamo.',
    ],
    legalRefs: [6, 9, 10, 22, 26, 33, 37, 38, 84, 100],
    templateId: 'telecom',
  ),
  Guide(
    id: 'garantia',
    topic: 'Garantías de productos',
    claimTitle: 'Reclamo por producto defectuoso, garantía o devolución',
    summary: 'Qué exigir cuando un producto nuevo falla, no sirve como se ofreció o la garantía no se respeta.',
    intro: 'Cuando compras un bien, la persona proveedora debe responder por su idoneidad, calidad, '
        'seguridad y buen funcionamiento. Si el producto falla dentro de la garantía, debes reclamar por '
        'escrito y exigir reparación sin costo, reposición o devolución del dinero.',
    steps: [
      GuideStep(
        id: 'garantia-1',
        text: 'Conserva la factura, la garantía escrita y el empaque o accesorios del producto.',
      ),
      GuideStep(
        id: 'garantia-2',
        text: 'Si el producto falla, guarda fotos o videos del defecto y evita usarlo de forma que puedas '
            'agravar el daño.',
      ),
      GuideStep(
        id: 'garantia-3',
        text: 'Presenta el producto en el establecimiento o servicio técnico autorizado y solicita orden '
            'de servicio o constancia de recepción.',
      ),
      GuideStep(
        id: 'garantia-4',
        text: 'Presenta reclamo escrito ante el vendedor o proveedor dentro de los 30 días hábiles desde la '
            'recepción del bien o la factura (art. 100). El proveedor debe resolver en 10 días hábiles '
            '(art. 100).',
      ),
      GuideStep(
        id: 'garantia-5',
        text: 'La reparación cubierta por la garantía debe hacerse sin costo adicional dentro de un plazo '
            'máximo de 30 días calendario (art. 41). Si el bien no funciona de forma idónea y no es posible '
            'repararlo, debe reponerse por otro de iguales características o devolverse la suma pagada '
            '(art. 45).',
      ),
      GuideStep(
        id: 'garantia-6',
        text: 'Si no obtienes respuesta o solución, reclama ante la DIPRODEC dentro de los 30 días hábiles '
            'siguientes (art. 100) y aporta la carta, la factura, la garantía y las pruebas del defecto.',
      ),
    ],
    documents: [
      'Cédula de identidad (copia).',
      'Factura de compra y documento de garantía.',
      'Caja, accesorios y pruebas del defecto (fotos o videos).',
      'Orden de servicio o comprobante de entrega del producto al proveedor.',
      'Carta de reclamo con constancia de recepción y respuesta recibida, si existe.',
    ],
    whereToClaim: [
      ClaimEntity(
        name: 'Establecimiento vendedor o proveedor',
        description: 'Es quien responde directamente por la garantía del bien. Debe recibir tu reclamo '
            'escrito y resolverlo en 10 días hábiles (arts. 39 y 100).',
      ),
      ClaimEntity(
        name: 'Fabricante o importador',
        description: 'La garantía mínima del fabricante debe ser respetada y entregada por escrito; acude '
            'a él si el vendedor se niega o cierra (arts. 39 y 40).',
      ),
      ClaimEntity(
        name: 'DIPRODEC — MIFIC',
        description: 'Recibe reclamos y denuncias por incumplimiento de las garantías y de la Ley 842; '
            'puede citar a conciliación y resolver (arts. 88, 100 y 104).',
      ),
      ClaimEntity(
        name: 'Juzgados civiles',
        description: 'Si no se logra solución administrativa, puedes acudir a la vía judicial para exigir '
            'el cumplimiento o la indemnización de daños y perjuicios.',
      ),
    ],
    tips: [
      'Exige que la garantía conste por escrito con nombre y dirección del establecimiento, descripción '
          'del bien, plazo y condiciones (art. 40).',
      'No firmes documentos que liberen al proveedor de responsabilidad ni aceptes condiciones verbales '
          'que te perjudiquen.',
      'Si te ofrecen cambio o devolución, pide que consten por escrito el monto, la fecha y las condiciones.',
      'La garantía comercial no elimina los derechos que la Ley 842 te reconoce por defectos del producto '
          '(arts. 39 y 45).',
    ],
    legalRefs: [6, 9, 10, 39, 40, 41, 42, 45, 46, 100, 104, 111],
    templateId: 'producto',
  ),
  Guide(
    id: 'financiero',
    topic: 'Servicios financieros',
    claimTitle: 'Reclamo por tarjetas, préstamos, cargos no reconocidos o cláusulas abusivas',
    summary: 'Cómo reclamar ante tu banco o financiera y acudir a la SIBOIF si no te dan respuesta.',
    intro: 'La Ley 842 dedica un capítulo a los servicios financieros. Si tu banco o financiera te cobra '
        'cargos no reconocidos, aplica cláusulas abusivas, no te informa con claridad, niega el pago '
        'anticipado o no resuelve tu reclamo, puedes reclamar primero ante la entidad y luego ante la SIBOIF.',
    steps: [
      GuideStep(
        id: 'financiero-1',
        text: 'Revisa tu contrato, estado de cuenta y comprobantes. Identifica fechas, montos, número de '
            'tarjeta o préstamo y el cargo o cláusula que reclamas.',
      ),
      GuideStep(
        id: 'financiero-2',
        text: 'Solicita a la entidad información completa por escrito sobre el cargo, la tasa de interés, '
            'comisiones, pagos aplicados y saldo; puedes pedir extractos y justificantes (arts. 61 y 70).',
      ),
      GuideStep(
        id: 'financiero-3',
        text: 'Presenta reclamo escrito ante el servicio al cliente o la unidad de atención al usuario de '
            'la entidad financiera y pide número de gestión o constancia.',
      ),
      GuideStep(
        id: 'financiero-4',
        text: 'Si la entidad no resuelve o no estás de acuerdo, presenta tu reclamo ante la Dirección de '
            'Atención a las Personas Usuarias de Servicios Financieros de la SIBOIF (arts. 57, 58 y 71).',
      ),
      GuideStep(
        id: 'financiero-5',
        text: 'Si el problema es una cláusula abusiva, cítala y señala que las cláusulas abusivas en '
            'contratos financieros están reguladas en el artículo 64. Si hiciste pagos anticipados o quieres '
            'cancelar tu crédito de consumo, exige que no se te aplique penalidad (art. 68).',
      ),
      GuideStep(
        id: 'financiero-6',
        text: 'Si detectas cargos no reconocidos en tu tarjeta, solicita por escrito el bloqueo o la '
            'reposición y la reversión del cargo; la entidad debe darte información y trámite (arts. 66 y 70).',
      ),
    ],
    documents: [
      'Cédula de identidad (copia).',
      'Contrato de tarjeta, préstamo o cuenta.',
      'Estados de cuenta y comprobantes de pago.',
      'Capturas de la app, correos, mensajes o reclamos previos.',
      'Carta de reclamo con constancia de recepción.',
    ],
    whereToClaim: [
      ClaimEntity(
        name: 'Entidad financiera (banco, financiera o emisora)',
        description: 'Primera instancia. Presenta reclamo escrito por sus canales oficiales y solicita '
            'constancia; pide respuesta escrita y detallada.',
      ),
      ClaimEntity(
        name: 'SIBOIF — Superintendencia de Bancos y de Otras Instituciones Financieras',
        description: 'Aplica la Ley 842 en materia de servicios financieros. Los reclamos se presentan ante '
            'la Dirección de Atención a las Personas Usuarias de Servicios Financieros (arts. 53, 57, 58 y 71).',
      ),
      ClaimEntity(
        name: 'Comisión de Servicios Financieros',
        description: 'Instancia creada por la Ley 842 para conocer y resolver controversias que surjan en '
            'el ámbito de los servicios financieros (arts. 59 y 60).',
      ),
      ClaimEntity(
        name: 'Asociaciones de personas consumidoras',
        description: 'Pueden orientarte y acompañar tu gestión (arts. 94 y 95).',
      ),
    ],
    tips: [
      'Pide siempre el contrato firmado; la entidad está obligada a entregarte un ejemplar desde la firma '
          '(art. 62).',
      'No firmes pagarés, contratos o cláusulas en blanco; revisa tasas, comisiones y penalidades.',
      'Si decides pagar antes tu crédito de consumo, tienes derecho a la reducción de intereses y a no '
          'pagar penalidad por pago anticipado (art. 68).',
      'Guarda la constancia de cada llamada o visita con fecha, nombre del ejecutivo y número de gestión.',
    ],
    legalRefs: [6, 53, 54, 56, 57, 58, 59, 61, 62, 64, 65, 66, 68, 70, 71],
    templateId: 'financiero',
  ),
  Guide(
    id: 'comercio',
    topic: 'Comercio y publicidad',
    claimTitle: 'Reclamo por publicidad engañosa, precios, promociones o compras a distancia',
    summary: 'Qué hacer si te engañan con la publicidad, te cobran más del precio exhibido o no cumplen una promoción.',
    intro: 'La Ley 842 protege tu derecho a recibir información veraz, clara, completa y oportuna, a que '
        'se respete el precio exhibido y a que se cumpla lo ofrecido en la publicidad. Si compraste por '
        'internet, teléfono o fuera del establecimiento, también tienes derecho de retracto en los plazos '
        'de ley.',
    steps: [
      GuideStep(
        id: 'comercio-1',
        text: 'Guarda la evidencia: publicidad impresa o digital, capturas de la oferta, factura, ticket, '
            'comprobante de pago y mensajes con el vendedor.',
      ),
      GuideStep(
        id: 'comercio-2',
        text: 'Si el precio exhibido o anunciado es menor al cobrado, reclama de inmediato y pide que se te '
            'respete el precio más bajo; no se pueden imprimir o marcar varios precios en un mismo producto '
            'y, si hay enmiendas, pagas el más bajo (art. 24).',
      ),
      GuideStep(
        id: 'comercio-3',
        text: 'Si la publicidad o promoción no se cumple, presenta reclamo escrito al proveedor; está '
            'obligado a vender el bien o prestar el servicio en los términos y condiciones ofrecidos (art. 26).',
      ),
      GuideStep(
        id: 'comercio-4',
        text: 'Si compraste a distancia o fuera del establecimiento, puedes ejercer el derecho de retracto '
            'dentro de los cinco (5) días hábiles desde la recepción del bien (art. 81), salvo las '
            'excepciones del Reglamento.',
      ),
      GuideStep(
        id: 'comercio-5',
        text: 'Presenta reclamo escrito ante el proveedor dentro de los 30 días hábiles y, si no resuelve en '
            '10 días hábiles o no estás de acuerdo, acude a la DIPRODEC dentro de los 30 días hábiles '
            'siguientes (art. 100).',
      ),
      GuideStep(
        id: 'comercio-6',
        text: 'En los casos de publicidad engañosa, la persona proveedora debe probar la veracidad de las '
            'afirmaciones contenidas en su mensaje publicitario (art. 32).',
      ),
    ],
    documents: [
      'Cédula de identidad (copia).',
      'Factura, ticket o comprobante de pago.',
      'Anuncio, publicidad, promoción o captura de pantalla.',
      'Fotos del producto, etiqueta o precio exhibido.',
      'Carta de reclamo y respuesta del proveedor, si la hay.',
    ],
    whereToClaim: [
      ClaimEntity(
        name: 'Establecimiento o persona proveedora',
        description: 'Primera instancia. Presenta tu reclamo escrito y solicita constancia. Debe resolver en '
            '10 días hábiles (art. 100).',
      ),
      ClaimEntity(
        name: 'DIPRODEC — MIFIC',
        description: 'Órgano de aplicación de la Ley 842. Recibe reclamos y denuncias por publicidad '
            'engañosa, precios, promociones y demás infracciones (arts. 88, 90 y 100).',
      ),
      ClaimEntity(
        name: 'Delegaciones departamentales del MIFIC',
        description: 'Pueden recibir y tramitar reclamos fuera de Managua según la coordinación de la '
            'DIPRODEC.',
      ),
      ClaimEntity(
        name: 'Asociaciones de personas consumidoras',
        description: 'Pueden orientarte y representarte en el procedimiento (arts. 94 y 95).',
      ),
    ],
    tips: [
      'Toda promoción debe ser excepcional, temporal y verificable; si el anuncio dice «promoción» pero no '
          'lo es, reclama (art. 27).',
      'La información debe estar en español, ser clara y no inducir a error; conserva el anuncio con su '
          'fecha (arts. 22 y 30).',
      'Si pagaste con tarjeta, conserva el voucher y revisa tu estado de cuenta.',
      'En compras a distancia, revisa las condiciones y plazos antes de comprar; el retracto tiene plazos '
          'cortos (art. 81).',
    ],
    legalRefs: [6, 9, 10, 22, 23, 24, 26, 27, 30, 32, 37, 81, 100, 117],
    templateId: 'general',
  ),
];
