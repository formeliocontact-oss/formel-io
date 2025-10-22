// =============================================
// FORMELIO - UTILITY FUNCTIONS & HELPERS
// =============================================

import { type ClassValue, clsx } from 'clsx'
import { twMerge } from 'tailwind-merge'
import { format, formatDistanceToNow, parseISO } from 'date-fns'
import { fr } from 'date-fns/locale'

// =============================================
// TAILWIND CLASS MERGE
// =============================================

/**
 * Merge Tailwind CSS classes with proper precedence
 * @example cn('px-2 py-1', 'px-4') => 'py-1 px-4'
 */
export function cn(...inputs: ClassValue[]) {
  return twMerge(clsx(inputs))
}

// =============================================
// DATE FORMATTING
// =============================================

/**
 * Format date to French locale
 * @example formatDate('2025-10-22') => '22 octobre 2025'
 */
export function formatDate(
  date: string | Date,
  formatStr: string = 'dd MMMM yyyy'
): string {
  const dateObj = typeof date === 'string' ? parseISO(date) : date
  return format(dateObj, formatStr, { locale: fr })
}

/**
 * Format date to short format
 * @example formatDateShort('2025-10-22') => '22/10/2025'
 */
export function formatDateShort(date: string | Date): string {
  return formatDate(date, 'dd/MM/yyyy')
}

/**
 * Format date to time
 * @example formatTime('2025-10-22T14:30:00') => '14:30'
 */
export function formatTime(date: string | Date): string {
  return formatDate(date, 'HH:mm')
}

/**
 * Format date to datetime
 * @example formatDateTime('2025-10-22T14:30:00') => '22/10/2025 à 14:30'
 */
export function formatDateTime(date: string | Date): string {
  return formatDate(date, 'dd/MM/yyyy à HH:mm')
}

/**
 * Format relative time
 * @example formatRelativeTime('2025-10-22') => 'il y a 2 jours'
 */
export function formatRelativeTime(date: string | Date): string {
  const dateObj = typeof date === 'string' ? parseISO(date) : date
  return formatDistanceToNow(dateObj, { addSuffix: true, locale: fr })
}

// =============================================
// CURRENCY FORMATTING
// =============================================

/**
 * Format number as currency (EUR)
 * @example formatCurrency(1234.56) => '1 234,56 €'
 */
export function formatCurrency(
  amount: number,
  options?: Intl.NumberFormatOptions
): string {
  return new Intl.NumberFormat('fr-FR', {
    style: 'currency',
    currency: 'EUR',
    ...options
  }).format(amount)
}

/**
 * Format currency without decimals
 * @example formatCurrencyShort(1234.56) => '1 235 €'
 */
export function formatCurrencyShort(amount: number): string {
  return formatCurrency(amount, { maximumFractionDigits: 0 })
}

// =============================================
// FILE SIZE FORMATTING
// =============================================

/**
 * Format file size in bytes to human readable
 * @example formatFileSize(1536) => '1.5 Ko'
 */
export function formatFileSize(bytes: number): string {
  if (bytes === 0) return '0 octet'

  const k = 1024
  const sizes = ['octets', 'Ko', 'Mo', 'Go']
  const i = Math.floor(Math.log(bytes) / Math.log(k))

  return `${parseFloat((bytes / Math.pow(k, i)).toFixed(2))} ${sizes[i]}`
}

// =============================================
// STRING UTILITIES
// =============================================

/**
 * Truncate string with ellipsis
 * @example truncate('Hello World', 8) => 'Hello...'
 */
export function truncate(str: string, length: number): string {
  if (str.length <= length) return str
  return str.slice(0, length) + '...'
}

/**
 * Capitalize first letter
 * @example capitalize('hello') => 'Hello'
 */
export function capitalize(str: string): string {
  if (!str) return ''
  return str.charAt(0).toUpperCase() + str.slice(1).toLowerCase()
}

/**
 * Convert string to slug
 * @example slugify('Hello World!') => 'hello-world'
 */
export function slugify(str: string): string {
  return str
    .toLowerCase()
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '') // Remove accents
    .replace(/[^a-z0-9\s-]/g, '') // Remove special chars
    .trim()
    .replace(/\s+/g, '-') // Replace spaces with -
    .replace(/-+/g, '-') // Remove consecutive -
}

/**
 * Get initials from name
 * @example getInitials('Jean Dupont') => 'JD'
 */
export function getInitials(name: string): string {
  return name
    .split(' ')
    .map(part => part.charAt(0))
    .join('')
    .toUpperCase()
    .slice(0, 2)
}

// =============================================
// VALIDATION UTILITIES
// =============================================

/**
 * Validate SIRET number (14 digits)
 */
export function isValidSIRET(siret: string): boolean {
  return /^\d{14}$/.test(siret)
}

/**
 * Validate SIREN number (9 digits)
 */
export function isValidSIREN(siren: string): boolean {
  return /^\d{9}$/.test(siren)
}

/**
 * Validate French postal code
 */
export function isValidPostalCode(postalCode: string): boolean {
  return /^\d{5}$/.test(postalCode)
}

/**
 * Validate French phone number
 */
export function isValidPhoneNumber(phone: string): boolean {
  const cleaned = phone.replace(/[\s.-]/g, '')
  return /^(?:(?:\+|00)33|0)[1-9]\d{8}$/.test(cleaned)
}

/**
 * Validate email
 */
export function isValidEmail(email: string): boolean {
  return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)
}

/**
 * Validate password strength
 * Minimum 12 caractères, 1 majuscule, 1 minuscule, 1 chiffre, 1 caractère spécial
 */
export function isValidPassword(password: string): {
  isValid: boolean
  errors: string[]
} {
  const errors: string[] = []

  if (password.length < 12) {
    errors.push('Minimum 12 caractères')
  }
  if (!/[A-Z]/.test(password)) {
    errors.push('Au moins une majuscule')
  }
  if (!/[a-z]/.test(password)) {
    errors.push('Au moins une minuscule')
  }
  if (!/[0-9]/.test(password)) {
    errors.push('Au moins un chiffre')
  }
  if (!/[^A-Za-z0-9]/.test(password)) {
    errors.push('Au moins un caractère spécial')
  }

  return {
    isValid: errors.length === 0,
    errors
  }
}

// =============================================
// ARRAY UTILITIES
// =============================================

/**
 * Group array by key
 * @example groupBy([{type: 'A', value: 1}, {type: 'A', value: 2}], 'type')
 */
export function groupBy<T>(array: T[], key: keyof T): Record<string, T[]> {
  return array.reduce((result, item) => {
    const groupKey = String(item[key])
    if (!result[groupKey]) {
      result[groupKey] = []
    }
    result[groupKey].push(item)
    return result
  }, {} as Record<string, T[]>)
}

/**
 * Remove duplicates from array
 */
export function unique<T>(array: T[]): T[] {
  return Array.from(new Set(array))
}

/**
 * Sort array by key
 */
export function sortBy<T>(
  array: T[],
  key: keyof T,
  order: 'asc' | 'desc' = 'asc'
): T[] {
  return [...array].sort((a, b) => {
    const aVal = a[key]
    const bVal = b[key]

    if (aVal < bVal) return order === 'asc' ? -1 : 1
    if (aVal > bVal) return order === 'asc' ? 1 : -1
    return 0
  })
}

// =============================================
// DEBOUNCE & THROTTLE
// =============================================

/**
 * Debounce function
 */
export function debounce<T extends (...args: any[]) => any>(
  func: T,
  wait: number
): (...args: Parameters<T>) => void {
  let timeout: NodeJS.Timeout | null = null

  return function executedFunction(...args: Parameters<T>) {
    const later = () => {
      timeout = null
      func(...args)
    }

    if (timeout) clearTimeout(timeout)
    timeout = setTimeout(later, wait)
  }
}

/**
 * Throttle function
 */
export function throttle<T extends (...args: any[]) => any>(
  func: T,
  limit: number
): (...args: Parameters<T>) => void {
  let inThrottle: boolean = false

  return function executedFunction(...args: Parameters<T>) {
    if (!inThrottle) {
      func(...args)
      inThrottle = true
      setTimeout(() => (inThrottle = false), limit)
    }
  }
}

// =============================================
// DOWNLOAD UTILITIES
// =============================================

/**
 * Trigger file download from blob
 */
export function downloadBlob(blob: Blob, filename: string): void {
  const url = window.URL.createObjectURL(blob)
  const a = document.createElement('a')
  a.href = url
  a.download = filename
  document.body.appendChild(a)
  a.click()
  document.body.removeChild(a)
  window.URL.revokeObjectURL(url)
}

/**
 * Download file from URL
 */
export async function downloadFile(url: string, filename: string): Promise<void> {
  const response = await fetch(url)
  const blob = await response.blob()
  downloadBlob(blob, filename)
}

// =============================================
// CLIPBOARD UTILITIES
// =============================================

/**
 * Copy text to clipboard
 */
export async function copyToClipboard(text: string): Promise<boolean> {
  try {
    await navigator.clipboard.writeText(text)
    return true
  } catch (error) {
    console.error('Failed to copy to clipboard:', error)
    return false
  }
}

// =============================================
// COLOR UTILITIES
// =============================================

/**
 * Get badge color variant based on status
 */
export function getStatusColor(status: string): string {
  const colors: Record<string, string> = {
    en_attente_documents: 'yellow',
    en_verification: 'blue',
    en_traitement: 'orange',
    termine: 'green',
    bloque: 'red',
    payee: 'green',
    en_attente: 'yellow',
    annulee: 'gray',
    remboursee: 'purple'
  }

  return colors[status] || 'gray'
}

/**
 * Generate random color for avatar
 */
export function getAvatarColor(seed: string): string {
  const colors = [
    'bg-red-500',
    'bg-orange-500',
    'bg-amber-500',
    'bg-yellow-500',
    'bg-lime-500',
    'bg-green-500',
    'bg-emerald-500',
    'bg-teal-500',
    'bg-cyan-500',
    'bg-sky-500',
    'bg-blue-500',
    'bg-indigo-500',
    'bg-violet-500',
    'bg-purple-500',
    'bg-fuchsia-500',
    'bg-pink-500',
    'bg-rose-500'
  ]

  const hash = seed.split('').reduce((acc, char) => {
    return char.charCodeAt(0) + ((acc << 5) - acc)
  }, 0)

  return colors[Math.abs(hash) % colors.length]
}

// =============================================
// URL UTILITIES
// =============================================

/**
 * Build URL with query parameters
 */
export function buildUrl(
  baseUrl: string,
  params: Record<string, string | number | boolean | undefined>
): string {
  const url = new URL(baseUrl, window.location.origin)

  Object.entries(params).forEach(([key, value]) => {
    if (value !== undefined && value !== null && value !== '') {
      url.searchParams.set(key, String(value))
    }
  })

  return url.toString()
}

/**
 * Parse query string to object
 */
export function parseQueryString(
  queryString: string
): Record<string, string> {
  const params = new URLSearchParams(queryString)
  const result: Record<string, string> = {}

  params.forEach((value, key) => {
    result[key] = value
  })

  return result
}

// =============================================
// LOCAL STORAGE UTILITIES
// =============================================

/**
 * Safe localStorage getItem with JSON parse
 */
export function getLocalStorage<T>(key: string, defaultValue: T): T {
  if (typeof window === 'undefined') return defaultValue

  try {
    const item = window.localStorage.getItem(key)
    return item ? JSON.parse(item) : defaultValue
  } catch (error) {
    console.error('Error reading from localStorage:', error)
    return defaultValue
  }
}

/**
 * Safe localStorage setItem with JSON stringify
 */
export function setLocalStorage<T>(key: string, value: T): void {
  if (typeof window === 'undefined') return

  try {
    window.localStorage.setItem(key, JSON.stringify(value))
  } catch (error) {
    console.error('Error writing to localStorage:', error)
  }
}

/**
 * Remove item from localStorage
 */
export function removeLocalStorage(key: string): void {
  if (typeof window === 'undefined') return

  try {
    window.localStorage.removeItem(key)
  } catch (error) {
    console.error('Error removing from localStorage:', error)
  }
}

// =============================================
// ERROR HANDLING
// =============================================

/**
 * Extract error message from unknown error
 */
export function getErrorMessage(error: unknown): string {
  if (error instanceof Error) return error.message
  if (typeof error === 'string') return error
  return 'Une erreur est survenue'
}

/**
 * Check if error is a specific type
 */
export function isNetworkError(error: unknown): boolean {
  return (
    error instanceof Error &&
    (error.message.includes('fetch') ||
      error.message.includes('network') ||
      error.message.includes('NetworkError'))
  )
}

// =============================================
// SUPABASE UTILITIES
// =============================================

/**
 * Generate signed URL for private storage
 */
export async function getSignedUrl(
  supabase: any,
  bucket: string,
  path: string,
  expiresIn: number = 3600
): Promise<string | null> {
  try {
    const { data, error } = await supabase.storage
      .from(bucket)
      .createSignedUrl(path, expiresIn)

    if (error) throw error
    return data.signedUrl
  } catch (error) {
    console.error('Error creating signed URL:', error)
    return null
  }
}

/**
 * Upload file to Supabase Storage
 */
export async function uploadFile(
  supabase: any,
  bucket: string,
  path: string,
  file: File
): Promise<{ url: string | null; error: string | null }> {
  try {
    // Upload file
    const { data, error } = await supabase.storage
      .from(bucket)
      .upload(path, file, {
        cacheControl: '3600',
        upsert: false
      })

    if (error) throw error

    // Get public URL or signed URL depending on bucket
    const { data: urlData } = supabase.storage
      .from(bucket)
      .getPublicUrl(data.path)

    return { url: urlData.publicUrl, error: null }
  } catch (error) {
    console.error('Error uploading file:', error)
    return { url: null, error: getErrorMessage(error) }
  }
}

// =============================================
// SEARCH & FILTER UTILITIES
// =============================================

/**
 * Simple fuzzy search
 */
export function fuzzySearch(
  items: any[],
  query: string,
  keys: string[]
): any[] {
  if (!query) return items

  const lowerQuery = query.toLowerCase()

  return items.filter(item => {
    return keys.some(key => {
      const value = String(item[key] || '').toLowerCase()
      return value.includes(lowerQuery)
    })
  })
}

/**
 * Filter by multiple criteria
 */
export function filterBy<T>(
  items: T[],
  filters: Partial<Record<keyof T, any>>
): T[] {
  return items.filter(item => {
    return Object.entries(filters).every(([key, value]) => {
      if (value === undefined || value === null || value === '') return true
      return item[key as keyof T] === value
    })
  })
}

// =============================================
// EXPORT CSV
// =============================================

/**
 * Convert array of objects to CSV
 */
export function arrayToCSV<T extends Record<string, any>>(
  data: T[],
  headers?: Record<keyof T, string>
): string {
  if (data.length === 0) return ''

  const keys = Object.keys(data[0]) as (keyof T)[]
  const headerRow = headers
    ? keys.map(key => headers[key] || String(key)).join(';')
    : keys.join(';')

  const rows = data.map(item => {
    return keys
      .map(key => {
        const value = item[key]
        // Escape quotes and wrap in quotes if contains comma
        if (typeof value === 'string' && (value.includes(';') || value.includes('"'))) {
          return `"${value.replace(/"/g, '""')}"`
        }
        return value
      })
      .join(';')
  })

  return [headerRow, ...rows].join('\n')
}

/**
 * Download data as CSV file
 */
export function downloadCSV<T extends Record<string, any>>(
  data: T[],
  filename: string,
  headers?: Record<keyof T, string>
): void {
  const csv = arrayToCSV(data, headers)
  const blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' })
  downloadBlob(blob, `${filename}.csv`)
}

// =============================================
// NOTIFICATION HELPERS
// =============================================

/**
 * Request notification permission
 */
export async function requestNotificationPermission(): Promise<boolean> {
  if (!('Notification' in window)) {
    console.log('This browser does not support notifications')
    return false
  }

  if (Notification.permission === 'granted') {
    return true
  }

  if (Notification.permission !== 'denied') {
    const permission = await Notification.requestPermission()
    return permission === 'granted'
  }

  return false
}

/**
 * Send browser notification
 */
export function sendNotification(
  title: string,
  options?: NotificationOptions
): void {
  if (Notification.permission === 'granted') {
    new Notification(title, options)
  }
}
