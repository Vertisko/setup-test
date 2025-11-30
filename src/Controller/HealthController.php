<?php

namespace App\Controller;

use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\HttpFoundation\JsonResponse;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\Routing\Attribute\Route;

class HealthController extends AbstractController
{
    #[Route('/healthz', name: 'health_check', methods: ['GET'])]
    public function healthCheck(): JsonResponse
    {
        $health = [
            'status' => 'healthy',
            'timestamp' => (new \DateTime())->format(\DateTime::ATOM),
            'service' => 'setup-test',
            'version' => '1.0.0',
            'checks' => [
                'application' => 'ok',
                'php' => [
                    'version' => PHP_VERSION,
                    'status' => 'ok'
                ]
            ]
        ];

        return $this->json($health, Response::HTTP_OK);
    }

    #[Route('/readyz', name: 'readiness_check', methods: ['GET'])]
    public function readinessCheck(): JsonResponse
    {
        // Here you can add more complex checks like database connectivity
        $ready = [
            'status' => 'ready',
            'timestamp' => (new \DateTime())->format(\DateTime::ATOM),
        ];

        return $this->json($ready, Response::HTTP_OK);
    }

    #[Route('/livez', name: 'liveness_check', methods: ['GET'])]
    public function livenessCheck(): JsonResponse
    {
        // Simple liveness check - if this responds, the application is alive
        return $this->json([
            'status' => 'alive',
            'timestamp' => (new \DateTime())->format(\DateTime::ATOM),
        ], Response::HTTP_OK);
    }
}
