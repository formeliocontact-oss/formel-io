// =============================================
// FORMELIO - CONSTANTS AND CONFIGURATION
// =============================================

// =============================================
// SITE CONFIGURATION
// =============================================

export const siteConfig = {
  name: 'Formelio',
  description: 'Plateforme de sous-traitance de formalités juridiques pour notaires, avocats et experts-comptables',
  url: process.env.NEXT_PUBLIC_APP_URL || 'https://formelio.fr',
  ogImage: 'https://formelio.fr/og-image.jpg',
  keywords: [
    'formalités juridiques',
    'sous-traitance juridique',
    'notaires',
    'avocats',
    'experts-comptables',
    'constitution société',
    'greffe',
    'dépôt actes',
    'modifications statutaires',
    'droit des sociétés'
  ],
  links: {
    twitter: 'https://twitter.com/formelio',
    linkedin: 'https://linkedin.com/company/formelio',
    github: 'https://github.com/formelio'
  },
  contact: {
    email: 'contact@formelio.fr',
    phone: '+33 1 23 45 67 89',
    address: '123 Avenue de la République, 75011 Paris'
  }
}

// =============================================
// ENUMS & TYPES
// =============================================

export const USER_ROLES = {
  CLIENT: 'client',
  ADMIN: 'admin',
  JURISTE: 'juriste'
} as const

export const PROFESSIONS = {
  NOTAIRE: 'notaire',
  AVOCAT: 'avocat',
  EXPERT_COMPTABLE: 'expert_comptable',
  AUTRE: 'autre'
} as const

export const PROFESSION_LABELS: Record<keyof typeof PROFESSIONS, string> = {
  NOTAIRE: 'Notaire',
  AVOCAT: 'Avocat',
  EXPERT_COMPTABLE: 'Expert-comptable',
  AUTRE: 'Autre'
}

export const FORMALITE_TYPES = {
  CONSTITUTION: 'constitution',
  MODIFICATION: 'modification',
  CESSION: 'cession',
  TRANSFORMATION: 'transformation',
  DISSOLUTION: 'dissolution',
  AUTRE: 'autre'
} as const

export const FORMALITE_LABELS: Record<keyof typeof FORMALITE_TYPES, string> = {
  CONSTITUTION: 'Constitution de société',
  MODIFICATION: 'Modification statutaire',
  CESSION: 'Cession de parts/actions',
  TRANSFORMATION: 'Transformation',
  DISSOLUTION: 'Dissolution/Liquidation',
  AUTRE: 'Autre'
}

export const DOSSIER_STATUS = {
  EN_ATTENTE_DOCUMENTS: 'en_attente_documents',
  EN_VERIFICATION: 'en_verification',
  EN_TRAITEMENT: 'en_traitement',
  TERMINE: 'termine',
  BLOQUE: 'bloque'
} as const

export const DOSSIER_STATUS_LABELS: Record<keyof typeof DOSSIER_STATUS, string> = {
  EN_ATTENTE_DOCUMENTS: 'En attente de documents',
  EN_VERIFICATION: 'En cours de vérification',
  EN_TRAITEMENT: 'En traitement',
  TERMINE: 'Terminé',
  BLOQUE: 'Bloqué'
}

export const DOSSIER_STATUS_COLORS: Record<keyof typeof DOSSIER_STATUS, string> = {
  EN_ATTENTE_DOCUMENTS: 'yellow',
  EN_VERIFICATION: 'blue',
  EN_TRAITEMENT: 'orange',
  TERMINE: 'green',
  BLOQUE: 'red'
}

export const URGENCE_LEVELS = {
  NORMAL: 'normal',
  URGENT: 'urgent'
} as const

export const URGENCE_LABELS: Record<keyof typeof URGENCE_LEVELS, string> = {
  NORMAL: 'Normal',
  URGENT: 'Urgent'
}

export const TIMELINE_EVENT_TYPES = {
  CREATION: 'creation',
  CHANGEMENT_STATUT: 'changement_statut',
  DOCUMENT_AJOUTE: 'document_ajoute',
  COMMENTAIRE: 'commentaire',
  MESSAGE: 'message',
  CLOTURE: 'cloture'
} as const

export const DOCUMENT_ORIGINS = {
  CLIENT: 'client',
  FORMELIO: 'formelio'
} as const

export const FACTURE_STATUS = {
  PAYEE: 'payee',
  EN_ATTENTE: 'en_attente',
  ANNULEE: 'annulee',
  REMBOURSEE: 'remboursee'
} as const

export const FACTURE_STATUS_LABELS: Record<keyof typeof FACTURE_STATUS, string> = {
  PAYEE: 'Payée',
  EN_ATTENTE: 'En attente',
  ANNULEE: 'Annulée',
  REMBOURSEE: 'Remboursée'
}

export const PAYMENT_MODES = {
  CARTE: 'carte',
  VIREMENT: 'virement',
  PRELEVEMENT: 'prelevement'
} as const

export const PAYMENT_MODE_LABELS: Record<keyof typeof PAYMENT_MODES, string> = {
  CARTE: 'Carte bancaire',
  VIREMENT: 'Virement bancaire',
  PRELEVEMENT: 'Prélèvement'
}

export const MESSAGE_SENDER_TYPES = {
  CLIENT: 'client',
  ADMIN: 'admin'
} as const

export const CONVERSATION_STATUS = {
  OPEN: 'open',
  CLOSED: 'closed'
} as const

// =============================================
// FORMES JURIDIQUES
// =============================================

export const FORMES_JURIDIQUES = [
  'SARL',
  'SAS',
  'SASU',
  'SCI',
  'SA',
  'EURL',
  'SNC',
  'SCS',
  'SELARL',
  'SELAS',
  'Association',
  'Autre'
] as const

// =============================================
// TYPES DE DOCUMENTS
// =============================================

export const DOCUMENT_TYPES = {
  // Documents clients (constitution)
  STATUTS: 'statuts',
  PIECE_IDENTITE: 'piece_identite',
  JUSTIFICATIF_DOMICILIATION: 'justificatif_domiciliation',
  ATTESTATION_DEPOT_CAPITAL: 'attestation_depot_capital',
  DECLARATION_NON_CONDAMNATION: 'declaration_non_condamnation',
  POUVOIR_MANDATAIRE: 'pouvoir_mandataire',

  // Documents clients (modification)
  PV_AGE: 'pv_age',
  PV_DECISION: 'pv_decision',
  STATUTS_MODIFIES: 'statuts_modifies',

  // Documents Formelio
  KBIS: 'kbis',
  EXTRAIT_RCS: 'extrait_rcs',
  ATTESTATION_DEPOT: 'attestation_depot',
  JUSTIFICATIF_PUBLICATION: 'justificatif_publication',
  RAPPORT_TRAITEMENT: 'rapport_traitement',

  // Factures
  FACTURE: 'facture',
  AVOIR: 'avoir',

  AUTRE: 'autre'
} as const

export const DOCUMENT_TYPE_LABELS: Record<string, string> = {
  // Documents clients
  statuts: 'Statuts signés',
  piece_identite: 'Pièce d\'identité',
  justificatif_domiciliation: 'Justificatif de domiciliation',
  attestation_depot_capital: 'Attestation de dépôt de capital',
  declaration_non_condamnation: 'Déclaration de non-condamnation',
  pouvoir_mandataire: 'Pouvoir du mandataire',
  pv_age: 'Procès-verbal d\'AGE',
  pv_decision: 'Procès-verbal de décision',
  statuts_modifies: 'Statuts modifiés',

  // Documents Formelio
  kbis: 'Extrait Kbis',
  extrait_rcs: 'Extrait RCS',
  attestation_depot: 'Attestation de dépôt',
  justificatif_publication: 'Justificatif de publication',
  rapport_traitement: 'Rapport de traitement',

  // Factures
  facture: 'Facture',
  avoir: 'Avoir',

  autre: 'Autre document'
}

// Documents requis par type de formalité
export const REQUIRED_DOCUMENTS_BY_FORMALITE: Record<
  string,
  Array<{ type: string; label: string; required: boolean }>
> = {
  constitution: [
    { type: 'statuts', label: 'Statuts signés', required: true },
    { type: 'piece_identite', label: 'Pièces d\'identité des associés', required: true },
    { type: 'justificatif_domiciliation', label: 'Justificatif de domiciliation', required: true },
    { type: 'attestation_depot_capital', label: 'Attestation de dépôt de capital', required: true },
    { type: 'declaration_non_condamnation', label: 'Déclaration de non-condamnation', required: true },
    { type: 'pouvoir_mandataire', label: 'Pouvoir du mandataire', required: false }
  ],
  modification: [
    { type: 'pv_age', label: 'Procès-verbal d\'AGE ou décision', required: true },
    { type: 'statuts_modifies', label: 'Statuts mis à jour', required: true },
    { type: 'piece_identite', label: 'Pièces d\'identité (si nouveaux dirigeants)', required: false },
    { type: 'kbis', label: 'Kbis de moins de 3 mois', required: true }
  ],
  cession: [
    { type: 'autre', label: 'Acte de cession signé', required: true },
    { type: 'piece_identite', label: 'Pièces d\'identité cédant et cessionnaire', required: true },
    { type: 'kbis', label: 'Kbis de moins de 3 mois', required: true },
    { type: 'statuts', label: 'Statuts à jour', required: true }
  ],
  transformation: [
    { type: 'pv_age', label: 'Procès-verbal d\'AGE', required: true },
    { type: 'statuts_modifies', label: 'Nouveaux statuts', required: true },
    { type: 'kbis', label: 'Kbis de moins de 3 mois', required: true }
  ],
  dissolution: [
    { type: 'pv_age', label: 'Procès-verbal de dissolution', required: true },
    { type: 'kbis', label: 'Kbis de moins de 3 mois', required: true },
    { type: 'piece_identite', label: 'Pièce d\'identité du liquidateur', required: true }
  ],
  autre: [
    { type: 'autre', label: 'Documents à préciser', required: true }
  ]
}

// =============================================
// TARIFICATION
// =============================================

interface TarifLigne {
  designation: string
  montant_ht: number
}

interface Tarif {
  lignes: TarifLigne[]
  total_ht: number
  total_tva: number
  total_ttc: number
  delai_moyen: string
}

export const TARIFS: Record<string, Tarif> = {
  constitution: {
    lignes: [
      { designation: 'Constitution de société', montant_ht: 350 },
      { designation: 'Publication au Journal d\'Annonces Légales', montant_ht: 150 },
      { designation: 'Frais de greffe (Tribunal de Commerce)', montant_ht: 39.42 }
    ],
    total_ht: 539.42,
    total_tva: 107.88,
    total_ttc: 647.30,
    delai_moyen: '5-7 jours ouvrés'
  },
  modification: {
    lignes: [
      { designation: 'Modification statutaire', montant_ht: 250 },
      { designation: 'Publication au Journal d\'Annonces Légales', montant_ht: 150 },
      { designation: 'Frais de greffe', montant_ht: 195.38 }
    ],
    total_ht: 595.38,
    total_tva: 119.08,
    total_ttc: 714.46,
    delai_moyen: '3-5 jours ouvrés'
  },
  cession: {
    lignes: [
      { designation: 'Traitement cession de parts sociales', montant_ht: 300 },
      { designation: 'Publication au JAL', montant_ht: 150 },
      { designation: 'Frais de greffe', montant_ht: 195.38 }
    ],
    total_ht: 645.38,
    total_tva: 129.08,
    total_ttc: 774.46,
    delai_moyen: '3-5 jours ouvrés'
  },
  transformation: {
    lignes: [
      { designation: 'Transformation de société', montant_ht: 400 },
      { designation: 'Publication au JAL', montant_ht: 150 },
      { designation: 'Frais de greffe', montant_ht: 195.38 }
    ],
    total_ht: 745.38,
    total_tva: 149.08,
    total_ttc: 894.46,
    delai_moyen: '5-7 jours ouvrés'
  },
  dissolution: {
    lignes: [
      { designation: 'Dissolution de société', montant_ht: 350 },
      { designation: 'Publication au JAL', montant_ht: 150 },
      { designation: 'Frais de greffe', montant_ht: 195.38 }
    ],
    total_ht: 695.38,
    total_tva: 139.08,
    total_ttc: 834.46,
    delai_moyen: '5-7 jours ouvrés'
  },
  autre: {
    lignes: [
      { designation: 'Prestation sur devis', montant_ht: 0 }
    ],
    total_ht: 0,
    total_tva: 0,
    total_ttc: 0,
    delai_moyen: 'Sur devis'
  }
}

// Fonction helper pour calculer la tarification
export function calculatePricing(typeFormalite: string): Tarif {
  return TARIFS[typeFormalite] || TARIFS.autre
}

// =============================================
// VALIDATION RULES
// =============================================

export const VALIDATION_RULES = {
  PASSWORD: {
    MIN_LENGTH: 12,
    REQUIRE_UPPERCASE: true,
    REQUIRE_LOWERCASE: true,
    REQUIRE_NUMBER: true,
    REQUIRE_SPECIAL: true
  },
  SIRET: {
    LENGTH: 14,
    PATTERN: /^\d{14}$/
  },
  SIREN: {
    LENGTH: 9,
    PATTERN: /^\d{9}$/
  },
  POSTAL_CODE: {
    LENGTH: 5,
    PATTERN: /^\d{5}$/
  },
  PHONE: {
    MIN_LENGTH: 10,
    PATTERN: /^(?:(?:\+|00)33|0)\s*[1-9](?:[\s.-]*\d{2}){4}$/
  },
  FILE: {
    MAX_SIZE: 10 * 1024 * 1024, // 10Mo
    ALLOWED_TYPES: ['application/pdf'],
    ALLOWED_EXTENSIONS: ['.pdf']
  }
}

// =============================================
// NAVIGATION
// =============================================

export const MARKETING_NAV = [
  { name: 'Accueil', href: '/' },
  { name: 'Services', href: '/services' },
  { name: 'Tarifs', href: '/tarifs' },
  { name: 'Qui sommes-nous', href: '/qui-sommes-nous' },
  { name: 'Contact', href: '/contact' }
]

export const DASHBOARD_NAV = [
  {
    name: 'Vue d\'ensemble',
    href: '/dashboard',
    icon: 'LayoutDashboard',
    description: 'Tableau de bord principal'
  },
  {
    name: 'Dossiers',
    href: '/dashboard/dossiers',
    icon: 'FolderOpen',
    description: 'Gérer vos dossiers de formalités'
  },
  {
    name: 'Documents',
    href: '/dashboard/documents',
    icon: 'FileText',
    description: 'Bibliothèque de documents'
  },
  {
    name: 'Messages',
    href: '/dashboard/messages',
    icon: 'MessageSquare',
    description: 'Support et messagerie'
  },
  {
    name: 'Factures',
    href: '/dashboard/factures',
    icon: 'Receipt',
    description: 'Vos factures et paiements'
  },
  {
    name: 'Profil',
    href: '/dashboard/profil',
    icon: 'Settings',
    description: 'Paramètres de votre compte'
  }
]

export const ADMIN_NAV = [
  {
    name: 'Dashboard',
    href: '/admin',
    icon: 'LayoutDashboard'
  },
  {
    name: 'Dossiers',
    href: '/admin/dossiers',
    icon: 'FolderOpen'
  },
  {
    name: 'Clients',
    href: '/admin/clients',
    icon: 'Users'
  },
  {
    name: 'Facturation',
    href: '/admin/facturation',
    icon: 'Receipt'
  },
  {
    name: 'Statistiques',
    href: '/admin/stats',
    icon: 'BarChart'
  }
]

export const LEGAL_NAV = [
  { name: 'Mentions légales', href: '/legal/mentions-legales' },
  { name: 'Politique de confidentialité', href: '/legal/confidentialite' },
  { name: 'CGU', href: '/legal/cgu' },
  { name: 'CGV', href: '/legal/cgv' }
]

// =============================================
// TIMEOUTS & DELAYS
// =============================================

export const TIMEOUTS = {
  SESSION_IDLE: 30 * 60 * 1000, // 30 minutes
  DEBOUNCE_SEARCH: 300, // 300ms
  TOAST_DURATION: 5000, // 5 secondes
  NOTIFICATION_POLL: 60 * 1000 // 1 minute
}

// =============================================
// PAGINATION
// =============================================

export const PAGINATION = {
  DOSSIERS_PER_PAGE: 20,
  DOCUMENTS_PER_PAGE: 50,
  MESSAGES_PER_PAGE: 30,
  FACTURES_PER_PAGE: 20,
  NOTIFICATIONS_PER_PAGE: 50
}

// =============================================
// STORAGE BUCKET NAMES
// =============================================

export const STORAGE_BUCKETS = {
  CLIENT_DOCUMENTS: 'client-documents',
  FORMELIO_DOCUMENTS: 'formelio-documents',
  FACTURES: 'factures'
}

// =============================================
// EMAIL TEMPLATES
// =============================================

export const EMAIL_SUBJECTS = {
  INSCRIPTION_CONFIRMATION: 'Bienvenue sur Formelio - Confirmez votre email',
  DOSSIER_CREE: 'Votre dossier [NUMERO] a été créé',
  DOSSIER_STATUS_CHANGE: 'Mise à jour de votre dossier [NUMERO]',
  DOCUMENT_REQUIS: 'Documents manquants pour le dossier [NUMERO]',
  DOSSIER_TERMINE: 'Votre dossier [NUMERO] est terminé',
  FACTURE_EMISE: 'Votre facture [NUMERO]',
  NOUVEAU_MESSAGE: 'Nouveau message concernant le dossier [NUMERO]',
  PASSWORD_RESET: 'Réinitialisation de votre mot de passe'
}

// =============================================
// FEATURE FLAGS
// =============================================

export const FEATURES = {
  ENABLE_2FA: false, // À activer en Phase 3+
  ENABLE_REALTIME_MESSAGING: false, // Supabase Realtime
  ENABLE_OCR: false, // Phase 4
  ENABLE_API_GREFFE: false, // Phase 4
  ENABLE_WEBHOOKS: false, // Phase 5
  ENABLE_MULTI_USER: false // Phase 5
}

// =============================================
// MÉTADONNÉES JURIDIQUES
// =============================================

export const COMPANY_INFO = {
  raison_sociale: 'Formelio SAS',
  siret: '12345678900012',
  tva_intra: 'FR12345678901',
  capital_social: '10 000 €',
  rcs: 'RCS Paris B 123 456 789',
  adresse: '123 Avenue de la République',
  code_postal: '75011',
  ville: 'Paris',
  telephone: '+33 1 23 45 67 89',
  email: 'contact@formelio.fr'
}

// =============================================
// MESSAGES D'ERREUR
// =============================================

export const ERROR_MESSAGES = {
  GENERIC: 'Une erreur est survenue. Veuillez réessayer.',
  NETWORK: 'Erreur de connexion. Vérifiez votre connexion internet.',
  UNAUTHORIZED: 'Vous n\'êtes pas autorisé à effectuer cette action.',
  NOT_FOUND: 'La ressource demandée n\'existe pas.',
  VALIDATION: 'Les données saisies sont invalides.',
  FILE_TOO_LARGE: 'Le fichier dépasse la taille maximale autorisée (10Mo).',
  FILE_INVALID_TYPE: 'Type de fichier non autorisé. Seuls les PDF sont acceptés.',
  PASSWORD_WEAK: 'Le mot de passe ne respecte pas les critères de sécurité.',
  EMAIL_ALREADY_EXISTS: 'Cette adresse email est déjà utilisée.',
  SIRET_INVALID: 'Le numéro SIRET est invalide (14 chiffres requis).',
  PAYMENT_FAILED: 'Le paiement a échoué. Veuillez réessayer.'
}

// =============================================
// MESSAGES DE SUCCÈS
// =============================================

export const SUCCESS_MESSAGES = {
  DOSSIER_CREATED: 'Dossier créé avec succès',
  DOCUMENT_UPLOADED: 'Document uploadé avec succès',
  PROFILE_UPDATED: 'Profil mis à jour avec succès',
  MESSAGE_SENT: 'Message envoyé avec succès',
  PAYMENT_SUCCESS: 'Paiement effectué avec succès',
  CONTACT_SENT: 'Votre message a été envoyé. Nous vous répondrons rapidement.'
}

// =============================================
// EXPORT
// =============================================

export type UserRole = typeof USER_ROLES[keyof typeof USER_ROLES]
export type Profession = typeof PROFESSIONS[keyof typeof PROFESSIONS]
export type FormaliteType = typeof FORMALITE_TYPES[keyof typeof FORMALITE_TYPES]
export type DossierStatus = typeof DOSSIER_STATUS[keyof typeof DOSSIER_STATUS]
export type UrgenceLevel = typeof URGENCE_LEVELS[keyof typeof URGENCE_LEVELS]
export type FactureStatus = typeof FACTURE_STATUS[keyof typeof FACTURE_STATUS]
export type PaymentMode = typeof PAYMENT_MODES[keyof typeof PAYMENT_MODES]
