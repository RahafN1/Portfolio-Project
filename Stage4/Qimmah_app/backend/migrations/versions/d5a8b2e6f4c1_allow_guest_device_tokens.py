"""allow device tokens without a user (guests)

Revision ID: d5a8b2e6f4c1
Revises: c4f7a1d8e3b5
"""
from alembic import op
import sqlalchemy as sa

revision = 'd5a8b2e6f4c1'
down_revision = 'c4f7a1d8e3b5'
branch_labels = None
depends_on = None


def upgrade():
    with op.batch_alter_table('device_tokens') as batch_op:
        batch_op.alter_column('user_id', existing_type=sa.Integer(), nullable=True)


def downgrade():
    op.execute('DELETE FROM device_tokens WHERE user_id IS NULL')
    with op.batch_alter_table('device_tokens') as batch_op:
        batch_op.alter_column('user_id', existing_type=sa.Integer(), nullable=False)
