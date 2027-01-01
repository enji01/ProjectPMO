<?php

namespace App\Controllers;

use App\Models\MMember;
use App\Models\MMemberToken;
use CodeIgniter\HTTP\ResponseInterface;

/**
 * Base Controller REST API (adaptasi Pertemuan 11 + helper token & role RBAC).
 */
class RestfulController extends BaseController
{
    /**
     * Format response JSON standar sesuai modul Pertemuan 11.
     */
    protected function responseHasil(int $code, bool $status, $data): ResponseInterface
    {
        return $this->response
            ->setStatusCode($code)
            ->setJSON([
                'code'   => $code,
                'status' => $status,
                'data'   => $data,
            ]);
    }

    /**
     * [DI LUAR MATERI] Mengambil Bearer token dari header Authorization.
     */
    protected function getBearerToken(): ?string
    {
        $authHeader = $this->request->getHeaderLine('Authorization');
        if ($authHeader === '') {
            return null;
        }
        if (stripos($authHeader, 'Bearer ') === 0) {
            $token = trim(substr($authHeader, 7));
            return $token !== '' ? $token : null;
        }
        return null;
    }

    /**
     * [DI LUAR MATERI] Memvalidasi token sesi pada `member_token` dan mengembalikan data akun.
     */
    protected function getAuthenticatedMember(): ?array
    {
        $token = $this->getBearerToken();
        if ($token === null) {
            return null;
        }

        $tokenModel = new MMemberToken();
        $tokenRow = $tokenModel->where('auth_key', $token)->first();
        if (!$tokenRow) {
            return null;
        }

        $memberModel = new MMember();
        $member = $memberModel->find((int) $tokenRow['member_id']);
        if (!$member) {
            return null;
        }

        unset($member['password']);
        return $member;
    }

    /**
     * Helper sederhana untuk mengecek apakah akun login memiliki role yang diizinkan.
     */
    protected function hasRole(?array $member, array $allowedRoles): bool
    {
        if ($member === null) {
            return false;
        }
        return in_array($member['role'], $allowedRoles, true);
    }

    /**
     * [DI LUAR MATERI] Menyeragamkan pembacaan body JSON, POST form, maupun PUT raw input.
     */
    protected function getInputArray(): array
    {
        $input = $this->request->getJSON(true);
        if (is_array($input) && !empty($input)) {
            return $input;
        }

        $post = $this->request->getPost();
        if (is_array($post) && !empty($post)) {
            return $post;
        }

        $raw = $this->request->getRawInput();
        return is_array($raw) ? $raw : [];
    }
}
