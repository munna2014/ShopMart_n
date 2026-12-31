<?php

namespace App\Mail;

use Illuminate\Bus\Queueable;
use Illuminate\Mail\Mailable;
use Illuminate\Mail\Mailables\Content;
use Illuminate\Mail\Mailables\Envelope;
use Illuminate\Queue\SerializesModels;

class OtpEmail extends Mailable
{
    use Queueable, SerializesModels;

    public $otp;
    public $userName;
    public $purpose;
    public $expiresMinutes;

    /**
     * Create a new message instance.
     */
    public function __construct($otp, $userName, $purpose = 'Email Verification', $expiresMinutes = null)
    {
        $this->otp = $otp;
        $this->userName = $userName;
        $this->purpose = $purpose;
        $this->expiresMinutes = $expiresMinutes ?? (int) config('otp.expiration_minutes', 5);
    }

    /**
     * Get the message envelope.
     */
    public function envelope(): Envelope
    {
        $subject = $this->purpose === 'Password Reset' 
            ? 'Password Reset Code - ShopMart' 
            : 'Verification Code - ShopMart';
            
        return new Envelope(
            subject: $subject,
        );
    }

    /**
     * Get the message content definition.
     */
    public function content(): Content
    {
        return new Content(
            html: 'emails.otp',
            text: 'emails.otp_text',
        );
    }

    /**
     * Get the attachments for the message.
     *
     * @return array<int, \Illuminate\Mail\Mailables\Attachment>
     */
    public function attachments(): array
    {
        return [];
    }
}
