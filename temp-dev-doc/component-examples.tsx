// =============================================
// FORMELIO - COMPONENT EXAMPLES
// =============================================
// Exemples de composants réutilisables pour le projet

import { Badge } from '@/components/ui/badge'
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card'
import { Button } from '@/components/ui/button'
import { Avatar, AvatarFallback } from '@/components/ui/avatar'
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuLabel,
  DropdownMenuSeparator,
  DropdownMenuTrigger
} from '@/components/ui/dropdown-menu'
import {
  AlertDialog,
  AlertDialogAction,
  AlertDialogCancel,
  AlertDialogContent,
  AlertDialogDescription,
  AlertDialogFooter,
  AlertDialogHeader,
  AlertDialogTitle
} from '@/components/ui/alert-dialog'
import { cn, formatDate, formatCurrency, getInitials, getStatusColor } from '@/lib/utils'
import {
  FileText,
  Download,
  MoreHorizontal,
  Clock,
  CheckCircle2,
  AlertCircle,
  XCircle,
  Loader2
} from 'lucide-react'

// =============================================
// STATUS BADGE
// Badge avec couleurs selon le statut
// =============================================

interface StatusBadgeProps {
  status: string
  label: string
  className?: string
}

export function StatusBadge({ status, label, className }: StatusBadgeProps) {
  const colorMap: Record<string, string> = {
    yellow: 'bg-yellow-100 text-yellow-800 dark:bg-yellow-900 dark:text-yellow-200',
    blue: 'bg-blue-100 text-blue-800 dark:bg-blue-900 dark:text-blue-200',
    orange: 'bg-orange-100 text-orange-800 dark:bg-orange-900 dark:text-orange-200',
    green: 'bg-green-100 text-green-800 dark:bg-green-900 dark:text-green-200',
    red: 'bg-red-100 text-red-800 dark:bg-red-900 dark:text-red-200',
    gray: 'bg-gray-100 text-gray-800 dark:bg-gray-900 dark:text-gray-200'
  }

  const color = getStatusColor(status)
  const colorClass = colorMap[color] || colorMap.gray

  return (
    <Badge
      variant="secondary"
      className={cn(colorClass, 'font-medium', className)}
    >
      {label}
    </Badge>
  )
}

// Usage:
// <StatusBadge status="en_verification" label="En vérification" />

// =============================================
// DOSSIER CARD
// Card affichant les infos d'un dossier
// =============================================

interface DossierCardProps {
  dossier: {
    id: string
    numero_dossier: string
    type_formalite: string
    denomination_sociale: string
    statut: string
    date_creation: string
    urgence: string
  }
  statusLabel: string
  typeLabel: string
  onView: () => void
}

export function DossierCard({ dossier, statusLabel, typeLabel, onView }: DossierCardProps) {
  return (
    <Card className="hover:shadow-md transition-shadow cursor-pointer" onClick={onView}>
      <CardHeader>
        <div className="flex items-start justify-between">
          <div className="space-y-1">
            <CardTitle className="text-lg">
              {dossier.numero_dossier}
            </CardTitle>
            <CardDescription className="line-clamp-1">
              {dossier.denomination_sociale}
            </CardDescription>
          </div>
          <StatusBadge status={dossier.statut} label={statusLabel} />
        </div>
      </CardHeader>
      <CardContent>
        <div className="space-y-2 text-sm">
          <div className="flex items-center gap-2 text-muted-foreground">
            <FileText className="w-4 h-4" />
            {typeLabel}
          </div>
          <div className="flex items-center gap-2 text-muted-foreground">
            <Clock className="w-4 h-4" />
            Créé le {formatDate(dossier.date_creation, 'dd/MM/yyyy')}
          </div>
          {dossier.urgence === 'urgent' && (
            <Badge variant="destructive" className="text-xs">
              Urgent
            </Badge>
          )}
        </div>
      </CardContent>
    </Card>
  )
}

// Usage:
// <DossierCard
//   dossier={dossier}
//   statusLabel="En vérification"
//   typeLabel="Constitution"
//   onView={() => router.push(`/dashboard/dossiers/${dossier.id}`)}
// />

// =============================================
// STATS CARD
// Card affichant une statistique
// =============================================

interface StatsCardProps {
  title: string
  value: number | string
  description?: string
  icon?: React.ComponentType<{ className?: string }>
  trend?: {
    value: number
    isPositive: boolean
  }
  className?: string
}

export function StatsCard({
  title,
  value,
  description,
  icon: Icon,
  trend,
  className
}: StatsCardProps) {
  return (
    <Card className={className}>
      <CardHeader className="flex flex-row items-center justify-between pb-2">
        <CardTitle className="text-sm font-medium text-muted-foreground">
          {title}
        </CardTitle>
        {Icon && <Icon className="w-4 h-4 text-muted-foreground" />}
      </CardHeader>
      <CardContent>
        <div className="text-2xl font-bold">{value}</div>
        {description && (
          <p className="text-xs text-muted-foreground mt-1">
            {description}
          </p>
        )}
        {trend && (
          <div className={cn(
            'text-xs mt-2',
            trend.isPositive ? 'text-green-600' : 'text-red-600'
          )}>
            {trend.isPositive ? '+' : ''}{trend.value}% vs mois dernier
          </div>
        )}
      </CardContent>
    </Card>
  )
}

// Usage:
// <StatsCard
//   title="Dossiers en cours"
//   value={12}
//   description="3 nécessitent votre attention"
//   icon={FolderOpen}
// />

// =============================================
// DOCUMENT LIST ITEM
// Ligne représentant un document
// =============================================

interface DocumentListItemProps {
  document: {
    id: string
    file_name: string
    file_size: number
    uploaded_at: string
    origine: 'client' | 'formelio'
  }
  onDownload: () => void
  onDelete?: () => void
  showActions?: boolean
}

export function DocumentListItem({
  document,
  onDownload,
  onDelete,
  showActions = true
}: DocumentListItemProps) {
  const formatFileSize = (bytes: number) => {
    if (bytes === 0) return '0 octet'
    const k = 1024
    const sizes = ['octets', 'Ko', 'Mo', 'Go']
    const i = Math.floor(Math.log(bytes) / Math.log(k))
    return `${parseFloat((bytes / Math.pow(k, i)).toFixed(2))} ${sizes[i]}`
  }

  return (
    <div className="flex items-center gap-3 p-3 border rounded-lg hover:bg-muted/50 transition-colors">
      <div className="p-2 bg-primary/10 rounded">
        <FileText className="w-5 h-5 text-primary" />
      </div>

      <div className="flex-1 min-w-0">
        <p className="text-sm font-medium truncate">{document.file_name}</p>
        <div className="flex items-center gap-2 text-xs text-muted-foreground">
          <span>{formatFileSize(document.file_size)}</span>
          <span>•</span>
          <span>{formatDate(document.uploaded_at, 'dd/MM/yyyy à HH:mm')}</span>
          {document.origine === 'formelio' && (
            <>
              <span>•</span>
              <Badge variant="secondary" className="text-xs">
                Formelio
              </Badge>
            </>
          )}
        </div>
      </div>

      {showActions && (
        <div className="flex items-center gap-2">
          <Button
            variant="ghost"
            size="icon"
            onClick={onDownload}
            title="Télécharger"
          >
            <Download className="w-4 h-4" />
          </Button>

          {onDelete && document.origine === 'client' && (
            <DropdownMenu>
              <DropdownMenuTrigger asChild>
                <Button variant="ghost" size="icon">
                  <MoreHorizontal className="w-4 h-4" />
                </Button>
              </DropdownMenuTrigger>
              <DropdownMenuContent align="end">
                <DropdownMenuItem onClick={onDelete} className="text-destructive">
                  Supprimer
                </DropdownMenuItem>
              </DropdownMenuContent>
            </DropdownMenu>
          )}
        </div>
      )}
    </div>
  )
}

// Usage:
// <DocumentListItem
//   document={document}
//   onDownload={() => downloadFile(document.file_url, document.file_name)}
//   onDelete={() => handleDelete(document.id)}
// />

// =============================================
// TIMELINE ITEM
// Événement dans une timeline
// =============================================

interface TimelineItemProps {
  event: {
    id: string
    type_evenement: string
    commentaire: string
    created_at: string
    statut?: string
  }
  isLast?: boolean
}

export function TimelineItem({ event, isLast = false }: TimelineItemProps) {
  const getIcon = (type: string) => {
    switch (type) {
      case 'creation':
        return <CheckCircle2 className="w-4 h-4" />
      case 'changement_statut':
        return <AlertCircle className="w-4 h-4" />
      case 'document_ajoute':
        return <FileText className="w-4 h-4" />
      case 'cloture':
        return <CheckCircle2 className="w-4 h-4" />
      default:
        return <Clock className="w-4 h-4" />
    }
  }

  const getColor = (type: string) => {
    switch (type) {
      case 'creation':
        return 'text-blue-500 bg-blue-100'
      case 'changement_statut':
        return 'text-orange-500 bg-orange-100'
      case 'document_ajoute':
        return 'text-green-500 bg-green-100'
      case 'cloture':
        return 'text-green-500 bg-green-100'
      default:
        return 'text-gray-500 bg-gray-100'
    }
  }

  return (
    <div className="relative flex gap-4 pb-8">
      {/* Ligne verticale */}
      {!isLast && (
        <div className="absolute left-[17px] top-[36px] bottom-0 w-px bg-border" />
      )}

      {/* Icon */}
      <div className={cn(
        'flex items-center justify-center w-9 h-9 rounded-full shrink-0',
        getColor(event.type_evenement)
      )}>
        {getIcon(event.type_evenement)}
      </div>

      {/* Content */}
      <div className="flex-1 pt-1">
        <p className="text-sm font-medium">{event.commentaire}</p>
        <p className="text-xs text-muted-foreground mt-1">
          {formatDate(event.created_at, "dd MMMM yyyy 'à' HH:mm")}
        </p>
        {event.statut && (
          <Badge variant="secondary" className="mt-2">
            {event.statut}
          </Badge>
        )}
      </div>
    </div>
  )
}

// Usage:
// {timeline.map((event, index) => (
//   <TimelineItem
//     key={event.id}
//     event={event}
//     isLast={index === timeline.length - 1}
//   />
// ))}

// =============================================
// USER AVATAR
// Avatar utilisateur avec fallback initiales
// =============================================

interface UserAvatarProps {
  user: {
    cabinet_name?: string
    email: string
  }
  size?: 'sm' | 'md' | 'lg'
  className?: string
}

export function UserAvatar({ user, size = 'md', className }: UserAvatarProps) {
  const sizeClasses = {
    sm: 'w-8 h-8 text-xs',
    md: 'w-10 h-10 text-sm',
    lg: 'w-12 h-12 text-base'
  }

  const name = user.cabinet_name || user.email
  const initials = getInitials(name)

  return (
    <Avatar className={cn(sizeClasses[size], className)}>
      <AvatarFallback>
        {initials}
      </AvatarFallback>
    </Avatar>
  )
}

// Usage:
// <UserAvatar user={user} size="md" />

// =============================================
// FACTURE LIST ITEM
// Ligne représentant une facture
// =============================================

interface FactureListItemProps {
  facture: {
    id: string
    numero_facture: string
    date_emission: string
    montant_ttc: number
    statut: string
    pdf_url?: string
  }
  statusLabel: string
  onDownload?: () => void
}

export function FactureListItem({ facture, statusLabel, onDownload }: FactureListItemProps) {
  return (
    <div className="flex items-center gap-4 p-4 border rounded-lg hover:bg-muted/50 transition-colors">
      <div className="flex-1">
        <div className="flex items-center gap-3">
          <p className="font-medium">{facture.numero_facture}</p>
          <StatusBadge status={facture.statut} label={statusLabel} />
        </div>
        <p className="text-sm text-muted-foreground mt-1">
          Émise le {formatDate(facture.date_emission, 'dd/MM/yyyy')}
        </p>
      </div>

      <div className="text-right">
        <p className="text-lg font-bold">
          {formatCurrency(facture.montant_ttc)}
        </p>
      </div>

      {facture.pdf_url && (
        <Button
          variant="outline"
          size="icon"
          onClick={onDownload}
          title="Télécharger la facture"
        >
          <Download className="w-4 h-4" />
        </Button>
      )}
    </div>
  )
}

// Usage:
// <FactureListItem
//   facture={facture}
//   statusLabel="Payée"
//   onDownload={() => downloadFile(facture.pdf_url, facture.numero_facture)}
// />

// =============================================
// EMPTY STATE
// État vide avec illustration et CTA
// =============================================

interface EmptyStateProps {
  icon: React.ComponentType<{ className?: string }>
  title: string
  description: string
  action?: {
    label: string
    onClick: () => void
  }
}

export function EmptyState({ icon: Icon, title, description, action }: EmptyStateProps) {
  return (
    <div className="flex flex-col items-center justify-center py-12 px-4 text-center">
      <div className="p-4 bg-muted rounded-full mb-4">
        <Icon className="w-8 h-8 text-muted-foreground" />
      </div>
      <h3 className="text-lg font-semibold mb-2">{title}</h3>
      <p className="text-muted-foreground max-w-md mb-6">{description}</p>
      {action && (
        <Button onClick={action.onClick}>
          {action.label}
        </Button>
      )}
    </div>
  )
}

// Usage:
// <EmptyState
//   icon={FolderOpen}
//   title="Aucun dossier"
//   description="Vous n'avez pas encore créé de dossier. Commencez par créer votre premier dossier."
//   action={{
//     label: 'Créer un dossier',
//     onClick: () => router.push('/dashboard/dossiers/nouveau')
//   }}
// />

// =============================================
// LOADING STATE
// État de chargement avec spinner
// =============================================

interface LoadingStateProps {
  message?: string
  className?: string
}

export function LoadingState({ message = 'Chargement...', className }: LoadingStateProps) {
  return (
    <div className={cn('flex flex-col items-center justify-center py-12', className)}>
      <Loader2 className="w-8 h-8 animate-spin text-primary mb-4" />
      <p className="text-muted-foreground">{message}</p>
    </div>
  )
}

// Usage:
// {isLoading && <LoadingState message="Chargement des dossiers..." />}

// =============================================
// ERROR STATE
// État d'erreur avec message et retry
// =============================================

interface ErrorStateProps {
  title?: string
  message: string
  onRetry?: () => void
  className?: string
}

export function ErrorState({
  title = 'Une erreur est survenue',
  message,
  onRetry,
  className
}: ErrorStateProps) {
  return (
    <div className={cn('flex flex-col items-center justify-center py-12 px-4 text-center', className)}>
      <div className="p-4 bg-destructive/10 rounded-full mb-4">
        <XCircle className="w-8 h-8 text-destructive" />
      </div>
      <h3 className="text-lg font-semibold mb-2">{title}</h3>
      <p className="text-muted-foreground max-w-md mb-6">{message}</p>
      {onRetry && (
        <Button onClick={onRetry} variant="outline">
          Réessayer
        </Button>
      )}
    </div>
  )
}

// Usage:
// {error && (
//   <ErrorState
//     message={error.message}
//     onRetry={() => refetch()}
//   />
// )}

// =============================================
// CONFIRMATION DIALOG
// Dialog de confirmation pour actions destructives
// =============================================

interface ConfirmDialogProps {
  open: boolean
  onOpenChange: (open: boolean) => void
  title: string
  description: string
  confirmLabel?: string
  cancelLabel?: string
  onConfirm: () => void
  isDestructive?: boolean
  isLoading?: boolean
}

export function ConfirmDialog({
  open,
  onOpenChange,
  title,
  description,
  confirmLabel = 'Confirmer',
  cancelLabel = 'Annuler',
  onConfirm,
  isDestructive = false,
  isLoading = false
}: ConfirmDialogProps) {
  return (
    <AlertDialog open={open} onOpenChange={onOpenChange}>
      <AlertDialogContent>
        <AlertDialogHeader>
          <AlertDialogTitle>{title}</AlertDialogTitle>
          <AlertDialogDescription>{description}</AlertDialogDescription>
        </AlertDialogHeader>
        <AlertDialogFooter>
          <AlertDialogCancel disabled={isLoading}>
            {cancelLabel}
          </AlertDialogCancel>
          <AlertDialogAction
            onClick={onConfirm}
            disabled={isLoading}
            className={isDestructive ? 'bg-destructive hover:bg-destructive/90' : ''}
          >
            {isLoading && <Loader2 className="w-4 h-4 mr-2 animate-spin" />}
            {confirmLabel}
          </AlertDialogAction>
        </AlertDialogFooter>
      </AlertDialogContent>
    </AlertDialog>
  )
}

// Usage:
// <ConfirmDialog
//   open={showDeleteDialog}
//   onOpenChange={setShowDeleteDialog}
//   title="Supprimer le dossier"
//   description="Êtes-vous sûr de vouloir supprimer ce dossier ? Cette action est irréversible."
//   confirmLabel="Supprimer"
//   onConfirm={handleDelete}
//   isDestructive
// />

// =============================================
// SEARCH INPUT
// Champ de recherche avec debounce
// =============================================

import { useState, useEffect } from 'react'
import { Input } from '@/components/ui/input'
import { Search, X } from 'lucide-react'

interface SearchInputProps {
  value: string
  onChange: (value: string) => void
  placeholder?: string
  debounce?: number
  className?: string
}

export function SearchInput({
  value,
  onChange,
  placeholder = 'Rechercher...',
  debounce = 300,
  className
}: SearchInputProps) {
  const [localValue, setLocalValue] = useState(value)

  useEffect(() => {
    const timer = setTimeout(() => {
      onChange(localValue)
    }, debounce)

    return () => clearTimeout(timer)
  }, [localValue, debounce, onChange])

  return (
    <div className={cn('relative', className)}>
      <Search className="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-muted-foreground" />
      <Input
        value={localValue}
        onChange={(e) => setLocalValue(e.target.value)}
        placeholder={placeholder}
        className="pl-9 pr-9"
      />
      {localValue && (
        <Button
          variant="ghost"
          size="icon"
          className="absolute right-1 top-1/2 -translate-y-1/2 h-7 w-7"
          onClick={() => {
            setLocalValue('')
            onChange('')
          }}
        >
          <X className="w-4 h-4" />
        </Button>
      )}
    </div>
  )
}

// Usage:
// <SearchInput
//   value={searchQuery}
//   onChange={setSearchQuery}
//   placeholder="Rechercher un dossier..."
// />

// =============================================
// PAGINATION
// Composant de pagination
// =============================================

interface PaginationProps {
  currentPage: number
  totalPages: number
  onPageChange: (page: number) => void
  className?: string
}

export function Pagination({ currentPage, totalPages, onPageChange, className }: PaginationProps) {
  const pages = Array.from({ length: totalPages }, (_, i) => i + 1)

  // Afficher max 7 pages
  const getVisiblePages = () => {
    if (totalPages <= 7) return pages

    if (currentPage <= 3) {
      return [...pages.slice(0, 5), '...', totalPages]
    }

    if (currentPage >= totalPages - 2) {
      return [1, '...', ...pages.slice(totalPages - 5)]
    }

    return [1, '...', currentPage - 1, currentPage, currentPage + 1, '...', totalPages]
  }

  const visiblePages = getVisiblePages()

  return (
    <div className={cn('flex items-center justify-center gap-1', className)}>
      <Button
        variant="outline"
        size="sm"
        onClick={() => onPageChange(currentPage - 1)}
        disabled={currentPage === 1}
      >
        Précédent
      </Button>

      {visiblePages.map((page, index) => (
        page === '...' ? (
          <span key={`ellipsis-${index}`} className="px-2">...</span>
        ) : (
          <Button
            key={page}
            variant={currentPage === page ? 'default' : 'outline'}
            size="sm"
            onClick={() => onPageChange(page as number)}
          >
            {page}
          </Button>
        )
      ))}

      <Button
        variant="outline"
        size="sm"
        onClick={() => onPageChange(currentPage + 1)}
        disabled={currentPage === totalPages}
      >
        Suivant
      </Button>
    </div>
  )
}

// Usage:
// <Pagination
//   currentPage={page}
//   totalPages={totalPages}
//   onPageChange={setPage}
// />

// =============================================
// NOTIFICATION BADGE
// Badge de notification avec compteur
// =============================================

interface NotificationBadgeProps {
  count: number
  children: React.ReactNode
  className?: string
}

export function NotificationBadge({ count, children, className }: NotificationBadgeProps) {
  return (
    <div className={cn('relative inline-block', className)}>
      {children}
      {count > 0 && (
        <span className="absolute -top-1 -right-1 flex items-center justify-center min-w-[20px] h-5 px-1 text-xs font-bold text-white bg-red-500 rounded-full">
          {count > 99 ? '99+' : count}
        </span>
      )}
    </div>
  )
}

// Usage:
// <NotificationBadge count={unreadCount}>
//   <Button variant="ghost" size="icon">
//     <Bell className="w-5 h-5" />
//   </Button>
// </NotificationBadge>
